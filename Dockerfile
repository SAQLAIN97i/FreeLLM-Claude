FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1 HOME=/home/agent PATH=/home/agent/.local/bin:/home/agent/.opencode/bin:/usr/local/bin:$PATH
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git bash python3 python3-venv python3-pip libatomic1 ripgrep ffmpeg jq tini procps nodejs npm && rm -rf /var/lib/apt/lists/* && useradd --create-home --shell /bin/bash agent && mkdir -p /workspace /home/agent/.config && chown -R agent:agent /workspace /home/agent
USER agent
WORKDIR /workspace
RUN curl -fsSL https://hermesagent.com/install.sh -o /tmp/hermes-install.sh && bash /tmp/hermes-install.sh && rm -f /tmp/hermes-install.sh
RUN curl -fsSL https://opencode.ai/v2/install -o /tmp/opencode-install.sh && bash /tmp/opencode-install.sh && rm -f /tmp/opencode-install.sh
COPY config/opencode-fcc.json /etc/opencode/fcc.json
COPY --chown=agent:agent scripts/check.sh /tmp/mausbot-agent-check
COPY --chown=agent:agent scripts/install-ecc.sh /tmp/mausbot-ecc-install
USER root
RUN install -m 0755 /tmp/mausbot-agent-check /usr/local/bin/mausbot-agent-check && install -m 0755 /tmp/mausbot-ecc-install /usr/local/bin/mausbot-ecc-install && rm /tmp/mausbot-agent-check /tmp/mausbot-ecc-install
USER agent
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
