FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1 HOME=/home/agent PATH=/home/agent/.local/bin:/home/agent/.opencode/bin:/usr/local/bin:$PATH
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git bash python3 python3-venv python3-pip nodejs npm ripgrep ffmpeg jq tini procps && rm -rf /var/lib/apt/lists/* && useradd --create-home --shell /bin/bash agent && mkdir -p /workspace /home/agent/.config && chown -R agent:agent /workspace /home/agent
USER agent
WORKDIR /workspace
RUN curl -fsSL https://hermesagent.com/install.sh -o /tmp/hermes-install.sh && bash /tmp/hermes-install.sh && rm -f /tmp/hermes-install.sh
RUN curl -fsSL https://opencode.ai/v2/install -o /tmp/opencode-install.sh && bash /tmp/opencode-install.sh && rm -f /tmp/opencode-install.sh
COPY --chown=agent:agent scripts/check.sh /tmp/mausbot-agent-check
USER root
RUN install -m 0755 /tmp/mausbot-agent-check /usr/local/bin/mausbot-agent-check && rm /tmp/mausbot-agent-check
USER agent
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
