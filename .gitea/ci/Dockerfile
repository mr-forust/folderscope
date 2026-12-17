FROM archlinux:base-devel@sha256:3dde0fca7dc76d464db92f9efeeb5a2d0559719c94b7dbb646b52f73fc1bff5e
RUN pacman -Syu --noconfirm --needed cmake ninja qt6-base qt6-tools python git curl \
    && rm -f /var/cache/pacman/pkg/*
WORKDIR /work
ENV HOME=/tmp
ENV CMAKE_BUILD_PARALLEL_LEVEL=1
