# syntax=docker/dockerfile:1

# Official ChatGPT desktop app for Linux (preview) running inside a
# browser-accessible Selkies desktop.
#
# Base: Debian 13 ("trixie") - one of the distributions officially
# supported by OpenAI for the Linux desktop app.
#
# The .deb is fetched from OpenAI's own download endpoint during the build.
# Rebuild the image to pick up a newer app version.

FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

LABEL org.opencontainers.image.title="ChatGPT Desktop (Linux) for unRAID"
LABEL org.opencontainers.image.description="Official OpenAI ChatGPT desktop app for Linux, streamed to the browser via Selkies"
LABEL org.opencontainers.image.url="https://developers.openai.com/codex/linux/linux-app"
LABEL org.opencontainers.image.source="https://github.com/gottschalkfelix4-source/chatgpt-unraid"

ENV DEBIAN_FRONTEND=noninteractive \
    TITLE="ChatGPT" \
    PIXELFLUX_WAYLAND=false \
    RESTART_APP=true \
    LIBGL_ALWAYS_SOFTWARE=1

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        dbus-x11 \
        desktop-file-utils \
        firefox-esr \
        fonts-dejavu-core \
        fonts-liberation \
        git \
        less \
        libsecret-1-0 \
        libxshmfence1 \
        libxss1 \
        libxtst6 \
        nano \
        openssh-client \
        procps \
        wmctrl \
        xterm; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) deb_arch="amd64" ;; \
        arm64) deb_arch="arm64" ;; \
        *) echo "Unsupported architecture: ${arch}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL --retry 3 -o /tmp/chatgpt.deb \
        "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_${deb_arch}.deb"; \
    apt-get install -y --no-install-recommends /tmp/chatgpt.deb; \
    rm -f /tmp/chatgpt.deb; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

COPY root/ /

RUN chmod +x \
    /usr/local/bin/chatgpt-start \
    /defaults/autostart \
    /defaults/autostart_wayland

EXPOSE 3000 3001
VOLUME /config
