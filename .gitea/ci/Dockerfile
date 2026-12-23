FROM archlinux:base-devel@sha256:9ab5aada7a50a0605f5ec839d8f8ea9213b64739cc9a0e4785d63f3b076eff28
RUN pacman -Syu --noconfirm --needed cmake ninja qt6-base qt6-tools python git curl \
    && rm -f /var/cache/pacman/pkg/*
WORKDIR /work
ENV HOME=/tmp
ENV CMAKE_BUILD_PARALLEL_LEVEL=1
