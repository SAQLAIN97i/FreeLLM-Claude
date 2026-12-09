# FreeLLM-Claude — Hermes + OpenCode workspace

Independent container workspace intended to run alongside MausBot. It installs Hermes Agent and OpenCode from official upstream installers and includes the upstream Free Claude Code (FCC) proxy as a separate, pinned service for provider routing and multi-key fallback.

> This repository is code, not a hosted server or free compute. A Linux host with Docker must run the agents. Model inference happens at the selected provider or a separately configured local runtime.

## Included
- Ubuntu 24.04 container with Hermes Agent, OpenCode, and the official Anthropic Claude Code CLI.
- Non-root agent user, persistent config/data volumes, and mounted workspace.
- OpenCode server bound to host loopback (127.0.0.1) with required password.
- An authenticated OpenCode server health check, startup scripts, and GitHub Actions validation.
- No provider keys or Telegram tokens committed.
- Separate FCC proxy service with API-key arrays, provider fallback support, bearer authentication, loopback-only host binding and persistent config.
- Optional Ollama container profile with persistent model storage and loopback-only API binding.
- Pinned ECC installer for compatible Hermes and OpenCode adapters.

## Requirements
- Linux host with Docker Engine and Docker Compose plugin.
- Internet access for installers and later provider/model access.
- 4 GB RAM is a practical starting point for agent tools, not a promise that large local LLMs will run.
- Free model tiers and anonymous endpoints can change, impose limits, or require accounts. No free inference endpoint is bundled.

## Quick start

The guided setup creates private local credentials in `.env`, builds and starts OpenCode and the authenticated MausBot bridge, then installs pinned ECC minimal adapters for Hermes and OpenCode and starts the pinned Free Claude Code proxy. FCC is pinned to upstream commit `c75de5aef096828c8f7bf93b3155c9942cb279a0` and runs separately from the Ubuntu agent image.

```bash
git clone https://github.com/SAQLAIN97i/FreeLLM-Claude.git
cd FreeLLM-Claude
./scripts/setup.sh
```

To verify later, run `./scripts/verify-runtime.sh`. To open the CLI workspace, run `./scripts/start-shell.sh`. Optional local inference is available with `bash scripts/start-ollama.sh`; it starts both Ollama and FCC, then downloads the model selected by `OLLAMA_MODEL` (default `qwen2.5:3b`).

Inside the container, provider authentication remains a separate user-authorized step:
```bash
mausbot-agent-check
hermes setup
opencode auth login
claude
```

ECC adapter installation runs automatically during guided setup. It installs the minimal Hermes adapter and builds/installs the minimal OpenCode adapter. It does not silently enable hooks, configure model providers, or claim full feature parity.

FCC supports multiple API keys per provider and automatic key fallback when a key fails. To configure two NVIDIA NIM keys, edit the private `.env` value to `FCC_NVIDIA_NIM_API_KEYS='["YOUR_KEY_1","YOUR_KEY_2"]'`. For two OpenRouter keys use `FCC_OPENROUTER_API_KEYS='["YOUR_KEY_1","YOUR_KEY_2"]'`. These must be real keys issued by the provider; FCC does not generate API keys or grant free inference. The proxy uses a separately generated `FCC_PROXY_TOKEN` and is reachable by containers at `http://free-claude-code:8082`; the host mapping is loopback-only at `127.0.0.1:8082`. The agent shell receives `ANTHROPIC_BASE_URL`, `ANTHROPIC_API_KEY`, and `ANTHROPIC_AUTH_TOKEN` for the FCC-compatible endpoint; Claude Code is installed alongside Hermes and OpenCode and inherits the same Anthropic-compatible FCC endpoint environment when launched in the agent shell. Claude Code still requires valid upstream provider credentials configured in FCC or a supported Claude account/API authentication; installing the CLI does not provide a Claude subscription or free model access. The native installer is Anthropic's recommended installation method and does not require a global npm install.  OpenCode additionally loads `config/opencode-fcc.json`, which explicitly sets the Anthropic provider base URL and API key using environment substitution. This routes Anthropic-compatible requests through FCC automatically without overwriting the user’s persistent OpenCode config. FCC defaults to NVIDIA NIM. The bundled OpenCode config exposes the pinned upstream default model as `anthropic/nvidia-nemotron-3-ultra`; select it in OpenCode after adding at least one valid NIM key (two for key fallback). The FCC Admin UI enforces localhost-only access; do not expose it publicly. Configure provider keys through the private environment or a trusted local Admin session. The Hermes and OpenCode configuration volumes persist across container restarts. To retrieve the local OpenCode server password, read the `OPENCODE_PASSWORD` value from your private `.env` file; never paste it into public chats or commit it.

Hermes may offer a no-account welcome option during interactive setup, but availability and limits are conditional. Check OpenCode's current model picker/docs for available free models; availability can change.\n\n### Verify real provider inference (opt-in)\n\nCI verifies FCC startup and rejects unauthenticated generation requests; it does not claim that a provider key works or that a model can generate. After adding a valid provider credential and selecting/configuring a model in FCC, open the agent shell and run a deliberate live request:\n\n```bash\nFCC_SMOKE_MODEL='your-provider-model-id' bash scripts/test-provider-inference.sh\n```\n\nThe script sends one short Anthropic Messages-compatible request through FCC, checks for a text response, and exits non-zero on provider/API errors. It requires the existing private FCC token and an explicit model ID. **This consumes provider quota/credits and is not run automatically by CI.** Run it only after configuring a provider. The selected model ID must match the model identifier FCC expects for that provider.

## Optional local models with Ollama

Ollama is optional and is not required by FCC. The `start-ollama.sh` helper starts both Ollama and FCC profiles so the proxy can resolve the Ollama service. FCC is configured to reach the Ollama container at `http://ollama:11434`; in the FCC Admin UI, select the Ollama provider and choose a model using the `ollama/<model-tag>` identifier. Start it with `./scripts/start-ollama.sh`; the script starts the Ollama service, waits for its API, and pulls `OLLAMA_MODEL` (default `qwen2.5:3b`). The model store persists in the `ollama_data` Docker volume. The API is bound to `127.0.0.1:11434` on the host. When launching the agent shell, use `docker compose --profile ollama --profile shell run --rm agent bash` so the shell can reach Ollama at `http://ollama:11434`. Configure Hermes or OpenCode to use their native Ollama provider/model selection. Local model speed and feasibility depend on available RAM/CPU/GPU; small quantized models are recommended on constrained hosts. Ollama is wired as an optional FCC provider endpoint. FCC can then route compatible Claude Code, Hermes, and OpenCode requests to a selected local model; actual model compatibility and tool-calling behavior must still be tested per model. This does not make Claude models run locally—the local model is the selected Ollama model.

## OpenCode local server
Set a strong password in .env, then run:
```bash
docker compose --profile server up -d --build opencode
docker compose ps
# Wait until the opencode service reports healthy.
docker compose logs -f opencode
```
The server maps to 127.0.0.1:4096 by default. Keep it private; use SSH forwarding or a trusted private tunnel for remote access. Do not expose the agent endpoint publicly without a reviewed authentication, TLS, firewall, and authorization design.

Stop with `docker compose --profile server down`.

## Persistence
Docker named volumes retain Hermes and OpenCode configuration/data. The workspace is mounted from ./workspace. Back up volumes before upgrades or destructive maintenance.

## MausBot integration status
The integrations/mausbot directory contains an authenticated task-intake MVP. Live MausBot runtime wiring, Telegram integration, shared agent execution, and end-to-end agent-to-agent orchestration are NOT implemented or tested yet.


## MausBot task bridge (MVP)
An authenticated task-intake service is included and started by guided setup. It stores tasks in SQLite, supports status lookup, and requires explicit approval before marking a task approved. It does **not** execute agents yet; live MausBot wiring and safe execution workers remain pending.

The guided setup generates a private `MAUSBOT_BRIDGE_TOKEN` in `.env`. Start the isolated loopback-only bridge with:
```bash
docker compose --profile bridge up -d --build mausbot-bridge
docker compose --profile bridge ps
```
The API is available on `127.0.0.1:8787`. See [bridge API and safety boundary](integrations/mausbot/README.md). Never publish the bearer token or expose this service publicly.

## Security
- Never commit .env, API keys, Telegram bot tokens, passwords, session databases, or provider credentials.
- Mount only workspace files the agents are allowed to modify.
- Agent shell/file tools are powerful. Review commands and changes; add human approval gates for destructive/external actions.
- Never send secrets or private repository content to anonymous/public model endpoints.
- Docker is not a complete security boundary. Review upstream installer changes before rebuilding.

## Official upstreams
- Hermes Agent: https://github.com/NousResearch/hermes-agent
- Hermes install docs: https://hermesagent.com/docs/getting-started/installation
- OpenCode: https://github.com/anomalyco/opencode
- OpenCode docs: https://opencode.ai/docs/

## Status
Bootstrap and CI image build are complete. CI now also smoke-tests the installed Hermes, OpenCode, and Claude Code CLI commands inside the built image. Runtime validation still requires a real Docker host: CI does not prove interactive provider setup, model inference, persistent deployment, or operation on an Android phone. FCC provides the provider-routing layer; actual provider keys, model selection, and successful inference still require user-owned provider credentials and runtime validation.
