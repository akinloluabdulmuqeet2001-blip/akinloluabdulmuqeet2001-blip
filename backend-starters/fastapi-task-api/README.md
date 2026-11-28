# Task API — FastAPI + SQLite

A small, runnable REST API demonstrating backend application fundamentals: typed request validation, CRUD operations, SQLite persistence, predictable HTTP errors, and automated tests.

## Stack
- Python 3.10+
- FastAPI and Pydantic
- SQLite (Python standard library)
- Pytest and FastAPI TestClient

## Run locally
```bash
cd backend-starters/fastapi-task-api
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Open `http://127.0.0.1:8000/docs` for interactive OpenAPI documentation.

## API
| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Service health |
| GET | `/tasks` | List tasks |
| POST | `/tasks` | Create a task |
| PATCH | `/tasks/{task_id}` | Update title or completion |
| DELETE | `/tasks/{task_id}` | Delete a task |

Example create request:
```json
{ "title": "Prepare product demo" }
```

## Tests
```bash
pytest -q
```

The database path can be configured with `TASK_API_DB`. The default is `tasks.db` in the current working directory.

## Scope and production notes
This is an educational portfolio starter, not a deployed production service. Before production use, add authentication and authorization, migrations, structured logging, rate limiting, backups, deployment configuration, and security review. Do not expose this demo database to sensitive information.
