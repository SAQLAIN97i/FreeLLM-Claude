# Roadmap

## M0 — Bootstrap
- [x] Docker Linux workspace and official installer steps
- [x] Persistent config/data volumes
- [x] Loopback-only password-protected OpenCode server
- [x] Secret-safe template and ignore rules
- [x] CI build, CLI smoke tests, server startup and authenticated health test
- [x] Guided local setup and runtime verification scripts

## M1 — Runtime and provider validation (requires the user's Docker host)
- [ ] Confirm setup and persistent volumes on the intended Codespace/host
- [ ] Complete interactive Hermes provider/model setup
- [ ] Complete interactive OpenCode provider/model setup
- [ ] Verify real model inference with both agents
- [ ] Verify restart persistence on the intended host

## M2 — MausBot bridge
- [x] Authenticated task intake API and SQLite persistence
- [x] Pending-approval state, explicit approval and cancellation before execution
- [x] Loopback-only Docker service, persistent volume and health check
- [x] Automated API tests and bridge image build in CI
- [ ] Connect adapter to a running MausBot instance
- [ ] Add execution workers only after agent CLI invocation and approval policy are validated
- [ ] Add running-task cancellation, per-tool policy and end-to-end integration tests

## M3 — FreeLLM routing
- [ ] Re-verify provider availability and terms at implementation time
- [ ] Add adapters, retries, rate limits, backoff, health checks and usage caps
- [ ] Redact logs and keep credentials out of Git

## M4 — Deployment
- [ ] Select and verify a persistent host
- [ ] Add supervised startup, monitoring and backups
- [ ] Add TLS/private access if remote access is required

No claim of end-to-end agent execution or model inference is made until runtime tests pass.
