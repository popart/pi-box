FROM node:22-slim

RUN useradd -m -u 10001 agent
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git fd-find ripgrep \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd

RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# Claude Code's postinstall downloads its platform-native binary, so unlike
# pi it needs to run normally (no --ignore-scripts).
RUN npm install -g @anthropic-ai/claude-code

USER agent
WORKDIR /workspace

ENTRYPOINT ["pi"]
