# syntax=docker/dockerfile:1

ARG DEBIAN_RELEASE=bookworm

# ---- chef base ----
FROM rust:1-slim-${DEBIAN_RELEASE} AS chef
WORKDIR /build
RUN apt-get update && apt-get install -y --no-install-recommends \
        pkg-config libssl-dev ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && cargo install cargo-chef --locked

# ---- planner: capture dependency graph ----
FROM chef AS planner
COPY . .
RUN cargo chef prepare --recipe-path recipe.json

# ---- builder ----
FROM chef AS builder
COPY --from=planner /build/recipe.json recipe.json
RUN cargo chef cook --release --recipe-path recipe.json
COPY . .
RUN cargo build --release --locked \
    && mkdir -p /out \
    && find target/release -maxdepth 1 -type f -executable -exec cp {} /out/ \;

# ---- runtime ----
FROM debian:${DEBIAN_RELEASE}-slim AS runtime
ARG BIN=app
ENV APP_BIN=${BIN}
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates libssl3 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home app

COPY --from=builder /out/ /usr/local/bin/

USER app

ENTRYPOINT ["/bin/sh", "-c", "exec \"$APP_BIN\" \"$@\"", "--"]
