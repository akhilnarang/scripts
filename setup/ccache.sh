#!/usr/bin/env bash

# Build the latest ccache release from source, unless the installed ccache
# (usually the distribution's package) is already that version or newer.

LATEST_TAG="$(git ls-remote --tags --refs https://github.com/ccache/ccache 'v*' |
    awk -F/ '{print $3}' | grep -E '^v[0-9]+(\.[0-9]+)+$' | sort -V | tail -n1)"
if [[ -z ${LATEST_TAG} ]]; then
    echo "Could not determine the latest ccache release"
    exit 1
fi
LATEST_VERSION="${LATEST_TAG#v}"

if command -v ccache > /dev/null; then
    INSTALLED_VERSION="$(ccache --version | awk 'NR == 1 {print $3}')"
    if printf '%s\n' "${LATEST_VERSION}" "${INSTALLED_VERSION}" | sort -V -C; then
        echo "ccache ${INSTALLED_VERSION} is installed and the latest release is ${LATEST_VERSION}, nothing to do"
        exit 0
    fi
    echo "Replacing ccache ${INSTALLED_VERSION} with ${LATEST_VERSION}"
fi

SRC_DIR="$(mktemp -d)"
git clone --depth 1 -b "${LATEST_TAG}" https://github.com/ccache/ccache.git "${SRC_DIR}" || exit 1
cmake -S "${SRC_DIR}" -B "${SRC_DIR}/build" -DCMAKE_BUILD_TYPE=Release || exit 1
cmake --build "${SRC_DIR}/build" -j"$(nproc)" || exit 1
sudo cmake --install "${SRC_DIR}/build" || exit 1
rm -rf "${SRC_DIR}"
ccache --version | head -n1
