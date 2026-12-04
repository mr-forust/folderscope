#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 COMMAND" >&2
    exit 2
fi
tools_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
image="folderscope-ci:$(sha256sum "$tools_root/.gitea/ci/Dockerfile" | cut -c 1-16)"
min_free_mib=5120
build_image=1
if ! command -v docker >/dev/null 2>&1; then
    if [[ "${FOLDERSCOPE_CI_NATIVE:-0}" != 1 ]]; then
        echo "Docker is required unless the isolated PR job explicitly enables native execution." >&2
        exit 1
    fi
    "$tools_root/scripts/check-runner.sh" --min-free-mib 512 cmake git ninja g++ pkg-config python3
    QT_QPA_PLATFORM=offscreen bash -euo pipefail -c "$1"
    exit
fi
if docker image inspect "$image" >/dev/null 2>&1; then
    min_free_mib=512
    build_image=0
fi
"$tools_root/scripts/check-runner.sh" --min-free-mib "$min_free_mib" docker git
# Check the Docker filesystem as well as the source filesystem.
docker_root="$(docker info --format '{{.DockerRootDir}}')"
FOLDERSCOPE_CHECK_PATH="$docker_root" "$tools_root/scripts/check-runner.sh" --min-free-mib "$min_free_mib" docker
if (( build_image )); then
    docker build --tag "$image" "$tools_root/.gitea/ci"
fi
docker run --rm --cpus=1 --memory=768m --pids-limit=512 \
    --user "$(id -u):$(id -g)" \
    --volume "$PWD:/work" --workdir /work \
    --env QT_QPA_PLATFORM=offscreen "$image" bash -euo pipefail -c "$1"
