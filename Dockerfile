# syntax=docker/dockerfile:1.7
# Container packaging for anomalyco/deadbolt: the headless CLI plus its daemon.
# Upstream ships no image; this builds the CLI from a pinned commit.
ARG RUST_VERSION=1.92

FROM rust:${RUST_VERSION}-bookworm AS build
ARG DEADBOLT_REPO=https://github.com/anomalyco/deadbolt
# Pinned upstream commit (branch heads move; the pin is the artifact).
ARG DEADBOLT_REF=86f1e5b6dd9be643c8ceb1c6d41709382287ba5c

RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git init -q \
 && git remote add origin "${DEADBOLT_REPO}" \
 && git fetch -q --depth 1 origin "${DEADBOLT_REF}" \
 && git checkout -q FETCH_HEAD

# `--locked` keeps the committed Cargo.lock; no app/UI features on a server.
RUN cargo build --release --locked -p deadbolt-cli \
 && strip target/release/deadbolt

FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10001 --create-home --shell /usr/sbin/nologin deadbolt \
 && install -d -o deadbolt -g deadbolt -m 0700 /data /home/deadbolt/.config /tmp/deadbolt-runtime

COPY --from=build /src/target/release/deadbolt /usr/local/bin/deadbolt

ENV DEADBOLT_HOME=/data \
    XDG_STATE_HOME=/data/.state \
    XDG_CONFIG_HOME=/home/deadbolt/.config \
    XDG_RUNTIME_DIR=/tmp/deadbolt-runtime

USER deadbolt
VOLUME ["/data"]

ENTRYPOINT ["/usr/local/bin/deadbolt"]
CMD ["daemon"]
