# Thin dev-container base: OS + build deps + mise binary only.
# All language tooling (rust, just, nextest, audit, chezmoi) is installed at
# container runtime by `scripts/setup` via mise — NOT baked here. This lets tool
# versions change by editing mise.toml without rebuilding the image.
#
# NOTE: separate from the production /Dockerfile (cargo-chef release build).
FROM mcr.microsoft.com/devcontainers/base:bookworm

# Build deps for Rust crates that link against OpenSSL (pkg-config + libssl-dev).
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        build-essential \
        pkg-config \
        libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Install mise via the official script (picks a build matching this OS's glibc).
RUN curl -fsSL https://mise.run | MISE_INSTALL_PATH=/usr/local/bin/mise sh

# Activate mise for all login/interactive shells (bash + zsh) of the dev user.
RUN echo 'eval "$(mise activate bash)"' >> /etc/bash.bashrc \
    && echo 'eval "$(mise activate zsh)"' >> /etc/zsh/zshrc
