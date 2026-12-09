# Roadmap

## M0 — Bootstrap
- [x] Docker Linux workspace and official installer steps
- [x] Persistent config/data volumes
- [x] Loopback-only OpenCode server profile and required password
- [x] Secret-safe template and ignore rules
- [x] CI workflow\n- [x] Guided local setup and runtime verification scripts

## M1 — Runtime validation (requires a Docker host)
- [ ] Build image on intended host (guided script provided)
- [ ] Confirm Hermes and OpenCode CLIs start
- [ ] Complete interactive Hermes provider/model setup
- [ ] Select and test a currently available free model
- [ ] Verify server authentication and persistence on the intended host

## M2 — MausBot integration (not implemented)
- [ ] Authenticated adapter contract, task queue, status and cancellation
- [ ] Per-agent permissions and human approval gates
- [ ] Integration tests against real MausBot

## M3 — FreeLLM routing (intentionally deferred)
- [ ] Re-verify free/anonymous endpoints and terms at implementation time
- [ ] Add adapters, retries, rate limits, backoff, health checks and usage caps
- [ ] Redact logs and keep credentials out of Git

## M4 — Deployment
- [ ] Select actual host (phone, VPS, or Linux machine)
- [ ] Add supervised startup, health monitoring and backups
- [ ] Add TLS/private access if remote access is required

No claim of end-to-end agent execution or model inference is made until runtime tests pass.
