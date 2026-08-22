#!/bin/sh
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$HERE/../.." && pwd)
CONTEXT_ROOT=${CONTEXT_ROOT:-$(CDPATH= cd -- "$REPO_ROOT/.." && pwd)}
DOWNLOAD_IMAGE=${DOWNLOAD_IMAGE:-openwrt-luan-download:24.10-arm64}
OUTPUT_DIR=${OUTPUT_DIR:-}
export DOCKER_BUILDKIT=1
case "${1:-}" in
  prepare|download)
    set --
    if [ -n "${BUILD_PROXY:-}" ]; then
      set -- --build-arg "http_proxy=$BUILD_PROXY" --build-arg "https_proxy=$BUILD_PROXY" \
        --build-arg "HTTP_PROXY=$BUILD_PROXY" --build-arg "HTTPS_PROXY=$BUILD_PROXY" \
        --build-arg "no_proxy=localhost,127.0.0.1,::1" --build-arg "NO_PROXY=localhost,127.0.0.1,::1"
    fi
    exec docker build "$@" --network default --target download --tag "$DOWNLOAD_IMAGE" --file "$HERE/Dockerfile" "$CONTEXT_ROOT"
    ;;
  compile)
    exec sh "$HERE/../compile-export.sh" "$DOWNLOAD_IMAGE" armsr armv8 "${OUTPUT_DIR:-$CONTEXT_ROOT/firmware/openwrt-24.10-arm64-$(date +%Y%m%d-%H%M%S)}"
    ;;
  *) printf '%s\n' "usage: $0 prepare|compile" >&2; exit 2 ;;
esac
