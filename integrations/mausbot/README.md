# MausBot bridge (task intake MVP)

This service provides an authenticated task-intake API for MausBot. It persists tasks in SQLite and requires explicit operator approval before a task can move from `pending_approval` to `approved`.

**Safety boundary:** this first version does not execute agent commands. It deliberately does not invoke shell, Hermes, or OpenCode. Agent execution, per-tool policy, human approval UI, cancellation of running jobs, and integration against the live MausBot runtime remain future work. Approval here is a state transition, not proof of execution.

## API
Set a long random `MAUSBOT_BRIDGE_TOKEN`. All `/v1/*` routes require `Authorization: Bearer <token>`. `GET /health` is unauthenticated and reveals no secrets.

- `POST /v1/tasks` JSON: `{"agent":"opencode","prompt":"..."}` -> creates `pending_approval`.
- `GET /v1/tasks` -> recent tasks.
- `GET /v1/tasks/{id}` -> task detail.
- `POST /v1/tasks/{id}/approve` JSON: `{"approved_by":"operator"}`.
- `POST /v1/tasks/{id}/cancel` -> cancels pending or approved tasks.

Prompts are limited to 12,000 characters and request bodies to 64 KiB. SQLite is stored in the mounted data volume.

## Run
Add a private token to `.env` (never commit it), then:
```sh
docker compose --profile bridge up -d --build mausbot-bridge
docker compose --profile bridge logs -f mausbot-bridge
```
The API binds to host loopback on port 8787 by default. Keep it private. Run tests with:
```sh
python3 integrations/mausbot/test_bridge.py
```
