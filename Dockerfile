FROM node:22-slim

RUN useradd -m -u 10001 agent
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git fd-find ripgrep make vim postgresql-client \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd

ARG GOLANG_VERSION=1.26.5
RUN curl -fsSL "https://go.dev/dl/go${GOLANG_VERSION}.linux-amd64.tar.gz" -o /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm /tmp/go.tar.gz
ENV PATH="/usr/local/go/bin:${PATH}"
# GOPATH/pkg/mod already persists via the ~/.pi /home/agent bind mount;
# GOCACHE defaults under ~/.cache which is tmpfs (wiped on restart), so
# point it at a dedicated named volume instead (see docker-compose.yml).
ENV GOCACHE=/home/agent/.gocache
RUN mkdir -p /home/agent/.gocache && chown agent:agent /home/agent/.gocache

RUN npm install -g --ignore-scripts @earendil-works/pi-coding-agent

# Claude Code's postinstall downloads its platform-native binary, so unlike
# pi it needs to run normally (no --ignore-scripts).
RUN npm install -g @anthropic-ai/claude-code

# uv manages Python versions/venvs per-project; no system Python needed.
# UV_CACHE_DIR is pointed at a dedicated named volume (see docker-compose.yml)
# instead of the default ~/.cache/uv, since ~/.cache is tmpfs (wiped on restart).
ENV UV_CACHE_DIR=/home/agent/.uvcache
RUN mkdir -p /home/agent/.uvcache && chown agent:agent /home/agent/.uvcache
RUN curl -LsSf https://astral.sh/uv/install.sh | UV_INSTALL_DIR=/usr/local/bin sh -s -- --no-modify-path

USER agent
WORKDIR /workspace

ENTRYPOINT ["pi"]
