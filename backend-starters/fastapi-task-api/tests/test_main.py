import pytest
from fastapi.testclient import TestClient

from app.main import app, initialize_database


@pytest.fixture()
def client(tmp_path, monkeypatch):
    monkeypatch.setenv("TASK_API_DB", str(tmp_path / "test.sqlite3"))
    initialize_database()
    with TestClient(app) as test_client:
        yield test_client


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_create_list_update_and_delete_task(client):
    created = client.post("/tasks", json={"title": "Ship the demo"})
    assert created.status_code == 201
    task = created.json()
    assert task["title"] == "Ship the demo"
    assert task["completed"] is False

    listed = client.get("/tasks")
    assert [item["id"] for item in listed.json()] == [task["id"]]

    updated = client.patch(f"/tasks/{task['id']}", json={"completed": True})
    assert updated.status_code == 200
    assert updated.json()["completed"] is True

    deleted = client.delete(f"/tasks/{task['id']}")
    assert deleted.status_code == 204
    assert client.get("/tasks").json() == []


def test_rejects_blank_title(client):
    response = client.post("/tasks", json={"title": "   "})
    assert response.status_code == 422


def test_missing_task_returns_404(client):
    response = client.patch("/tasks/999", json={"completed": True})
    assert response.status_code == 404
