FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV DEBIAN_FRONTEND=noninteractive

# Tauri v2 Linux build deps (same list as .github/workflows/build.yml),
# plus runtime bits WebKitGTK needs to actually open a window in the
# container (GL drivers, fonts, dbus).
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        pkg-config \
        curl \
        wget \
        file \
        libwebkit2gtk-4.1-dev \
        libxdo-dev \
        libssl-dev \
        libayatana-appindicator3-dev \
        librsvg2-dev \
        libgl1-mesa-dri \
        dbus-x11 \
        fonts-dejavu-core \
        xdg-utils \
    && rm -rf /var/lib/apt/lists/*
