# Roadmap

## M0 — Bootstrap
- [x] Docker Linux workspace and official installer steps
- [x] Install official Claude Code CLI in the agent image
- [x] Add optional Ollama service profile with persistent model volume
- [x] Persistent config/data volumes
- [x] Loopback-only password-protected OpenCode server
- [x] Secret-safe template and ignore rules
- [x] CI build, CLI smoke tests, server startup and authenticated health test
- [x] Guided local setup and runtime verification scripts

## M1 — Runtime and provider validation (requires the user's Docker host)
- [ ] Confirm setup and persistent volumes on the intended Codespace/host
- [ ] Complete interactive Hermes provider/model setup
- [ ] Complete interactive OpenCode provider/model setup
- [ ] Complete Claude Code authentication and FCC/provider model setup
- [ ] Run the opt-in FCC live-inference smoke test with a real provider key/model (script added; runtime credentials required)\n- [ ] Verify real model inference with Hermes, OpenCode, and Claude Code
- [ ] Pull and verify Ollama local inference on the intended host (startup helper now starts FCC and Ollama together)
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
- [x] Add upstream Free Claude Code as a separate pinned proxy service (AGPL-3.0-only)
- [x] Add authenticated internal API access and loopback-only host binding
- [x] Expose JSON-array provider key configuration for multi-key fallback (NVIDIA NIM and OpenRouter)
- [x] Persist FCC managed configuration in a named volume
- [x] Route Hermes Anthropic-compatible requests through FCC using container environment
- [x] Add OpenCode custom Anthropic endpoint configuration and expose the FCC default NVIDIA NIM model
- [x] Add proxy startup/authentication checks to CI and runtime verification
- [ ] Add two real provider API keys and verify automatic key rotation on a provider failure
- [ ] Verify live inference and model compatibility for Hermes and OpenCode
- [ ] Expand provider profiles, rate limits, usage caps and operational metrics
- [ ] Validate Claude Code compatibility against FCC and supported local provider routes
- [x] Keep credentials in private .env and out of Git

## M4 — Deployment
- [ ] Select and verify a persistent host
- [ ] Add supervised startup, monitoring and backups
- [ ] Add TLS/private access if remote access is required

No claim of end-to-end agent execution or model inference is made until runtime tests pass.
