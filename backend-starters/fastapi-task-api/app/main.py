"""A compact task-management REST API backed by SQLite."""
from __future__ import annotations

import os
import sqlite3
from contextlib import contextmanager
from pathlib import Path
from typing import Iterator

from fastapi import FastAPI, HTTPException, Response, status
from pydantic import BaseModel, ConfigDict, Field


def database_path() -> str:
    """Resolve the database path at call time so tests can override it."""
    return os.getenv("TASK_API_DB", "tasks.db")


@contextmanager
def connection() -> Iterator[sqlite3.Connection]:
    db = sqlite3.connect(database_path())
    db.row_factory = sqlite3.Row
    try:
        yield db
        db.commit()
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


def initialize_database() -> None:
    Path(database_path()).parent.mkdir(parents=True, exist_ok=True)
    with connection() as db:
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS tasks (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                title TEXT NOT NULL CHECK(length(trim(title)) BETWEEN 1 AND 160),
                completed INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )
            """
        )


class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=160)


class TaskUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")
    title: str | None = Field(default=None, min_length=1, max_length=160)
    completed: bool | None = None


class TaskOut(BaseModel):
    id: int
    title: str
    completed: bool
    created_at: str


app = FastAPI(
    title="Task API",
    description="A demonstration REST API with FastAPI and SQLite.",
    version="1.0.0",
)


@app.on_event("startup")
def on_startup() -> None:
    initialize_database()


def serialize(row: sqlite3.Row) -> TaskOut:
    return TaskOut(
        id=row["id"],
        title=row["title"],
        completed=bool(row["completed"]),
        created_at=row["created_at"],
    )


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/tasks", response_model=list[TaskOut])
def list_tasks() -> list[TaskOut]:
    with connection() as db:
        rows = db.execute(
            "SELECT id, title, completed, created_at FROM tasks ORDER BY id DESC"
        ).fetchall()
    return [serialize(row) for row in rows]


@app.post("/tasks", response_model=TaskOut, status_code=status.HTTP_201_CREATED)
def create_task(payload: TaskCreate) -> TaskOut:
    title = payload.title.strip()
    if not title:
        raise HTTPException(status_code=422, detail="Title cannot be blank")
    with connection() as db:
        cursor = db.execute("INSERT INTO tasks (title) VALUES (?)", (title,))
        row = db.execute(
            "SELECT id, title, completed, created_at FROM tasks WHERE id = ?",
            (cursor.lastrowid,),
        ).fetchone()
    return serialize(row)


@app.patch("/tasks/{task_id}", response_model=TaskOut)
def update_task(task_id: int, payload: TaskUpdate) -> TaskOut:
    changes = payload.model_dump(exclude_unset=True)
    if not changes:
        raise HTTPException(status_code=400, detail="Provide at least one field")
    if "title" in changes:
        title = (changes["title"] or "").strip()
        if not title:
            raise HTTPException(status_code=422, detail="Title cannot be blank")
        changes["title"] = title
    if "completed" in changes:
        changes["completed"] = int(bool(changes["completed"]))

    allowed = {"title", "completed"}
    if not set(changes).issubset(allowed):
        raise HTTPException(status_code=400, detail="Unsupported field")

    assignments = ", ".join(f"{field} = ?" for field in changes)
    values = list(changes.values()) + [task_id]
    with connection() as db:
        cursor = db.execute(
            f"UPDATE tasks SET {assignments} WHERE id = ?", values
        )
        if cursor.rowcount == 0:
            raise HTTPException(status_code=404, detail="Task not found")
        row = db.execute(
            "SELECT id, title, completed, created_at FROM tasks WHERE id = ?",
            (task_id,),
        ).fetchone()
    return serialize(row)


@app.delete("/tasks/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(task_id: int) -> Response:
    with connection() as db:
        cursor = db.execute("DELETE FROM tasks WHERE id = ?", (task_id,))
        if cursor.rowcount == 0:
            raise HTTPException(status_code=404, detail="Task not found")
    return Response(status_code=status.HTTP_204_NO_CONTENT)
