# Stage 1: Get official Node binaries
FROM node:20-slim AS node-binaries

ARG TARGETARCH

# Stage 2: Final development runtime
FROM python:3.12-slim

# Install core build and development tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    git \
    build-essential \
    clang \
    lld \
    openssh-client \
    socat \
    && rm -rf /var/lib/apt/lists/*

# Copy Node.js binaries and npm directly
COPY --from=node-binaries /usr/local/bin/node /usr/local/bin/
COPY --from=node-binaries /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# Install uv package manager
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# Install Blood toolchain (matches container arch: linux/amd64 or linux/arm64)
RUN curl -fsSL https://blood-lang.org/install.sh | sh
ENV PATH="/root/.blood/bin:${PATH}"

# Set default workspace directory
WORKDIR /workspace

# Install OpenCode globally
RUN npm install -g @opencode/cli

# Default command to entry point
ENTRYPOINT ["opencode"]