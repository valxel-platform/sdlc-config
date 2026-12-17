# The deployment's config as an image, pinned by digest in platform-foundation's releases.yaml like the
# tool's own (agentic-sdlc chart: configImage). The tool's pods copy /config into VALXEL_CONFIG_DIR
# before they start, so what runs is what the pin says, and a config change is a release: proposed,
# rehearsed and evaluated before it merges (agentic-sdlc valxel_sdlc.release_evals).
# The tool's own base image (agentic-sdlc's Dockerfile pins the same digest): only its `cp` is used.
FROM python:3.12-slim@sha256:5e2bdb1b0d542d5039cffb8181c65930093949194a65c365dfb1b0fe13a4fa5b
# The base's packages get their security fixes at build, as the tool's image does (agentic-sdlc Dockerfile).
RUN apt-get update && apt-get upgrade -y --no-install-recommends && rm -rf /var/lib/apt/lists/*
COPY config /config
USER 10001
