#!/usr/bin/env bash

# Build the latest git release from source, unless the installed git
# (usually the distribution's package) is already that version or newer.

LATEST_TAG="$(git ls-remote --tags --refs https://github.com/git/git 'v*' |
    awk -F/ '{print $3}' | grep -E '^v[0-9]+(\.[0-9]+)+$' | sort -V | tail -n1)"
if [[ -z ${LATEST_TAG} ]]; then
    echo "Could not determine the latest git release"
    exit 1
fi
LATEST_VERSION="${LATEST_TAG#v}"

INSTALLED_VERSION="$(git --version | awk '{print $3}')"
if printf '%s\n' "${LATEST_VERSION}" "${INSTALLED_VERSION}" | sort -V -C; then
    echo "git ${INSTALLED_VERSION} is installed and the latest release is ${LATEST_VERSION}, nothing to do"
    exit 0
fi
# Without the libcurl headers git builds without HTTPS support, which repo needs
if ! command -v curl-config > /dev/null; then
    echo "Install the libcurl development package first (libcurl4-openssl-dev on Debian/Ubuntu, libcurl-devel on Fedora)"
    exit 1
fi
echo "Replacing git ${INSTALLED_VERSION} with ${LATEST_VERSION}"

SRC_DIR="$(mktemp -d)"
git clone --depth 1 -b "${LATEST_TAG}" https://github.com/git/git "${SRC_DIR}" || exit 1
cd "${SRC_DIR}" || exit 1
make configure || exit 1
./configure --prefix=/usr/local --with-curl || exit 1
# git 2.52+ has optional parts written in Rust; leave them out when cargo is missing
MAKE_FLAGS=()
command -v cargo > /dev/null || MAKE_FLAGS+=(NO_RUST=YesPlease)
make -j"$(nproc)" "${MAKE_FLAGS[@]}" all || exit 1
sudo make "${MAKE_FLAGS[@]}" install || exit 1
cd - > /dev/null || exit 1
rm -rf "${SRC_DIR}"

/usr/local/bin/git --version
