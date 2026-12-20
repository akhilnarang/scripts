#!/usr/bin/env bash
#
# SPDX-License-Identifier: GPL-3.0-only
#
# Script to setup an Android 10+ build
# environment for Fedora 44+ / Rawhide.

# Kernel host tools (extract-cert, sign-file) in older kernels use the OpenSSL
# ENGINE API. Fedora 45+ ships OpenSSL 4, which dropped it, so use the
# OpenSSL 3 compat packages there. They conflict with openssl-devel 4, so if
# that is already installed (kernel-devel, akmods, ...) keep it and say how to swap.
if dnf -q repoquery openssl-devel-engine 2>/dev/null | grep -q .; then
    OPENSSL_PACKAGES=(openssl-devel openssl-devel-engine)
elif rpm -q openssl-devel >/dev/null 2>&1; then
    echo "openssl-devel (OpenSSL 4) is already installed, keeping it. Kernels that need the"
    echo "OpenSSL ENGINE API need the OpenSSL 3 headers instead:"
    echo "  sudo dnf swap openssl-devel openssl3-devel && sudo dnf install openssl3-devel-engine"
    OPENSSL_PACKAGES=(openssl-devel)
else
    OPENSSL_PACKAGES=(openssl3-devel openssl3-devel-engine)
fi

# Packages
sudo dnf install -y \
    android-tools \
    autoconf213 \
    bison \
    bzip2 \
    ccache \
    clang \
    curl \
    flex \
    gawk \
    gcc-c++ \
    git \
    git-lfs \
    glibc-devel \
    glibc-static \
    libstdc++-static \
    libX11-devel \
    make \
    mesa-libGL-devel \
    ncurses-devel \
    openssl \
    patch \
    zlib-devel \
    ncurses-devel.i686 \
    readline-devel.i686 \
    zlib-ng-compat-devel.i686 \
    libX11-devel.i686 \
    mesa-libGL-devel.i686 \
    glibc-devel.i686 \
    libstdc++.i686 \
    libXrandr.i686 \
    zip \
    perl-Digest-SHA \
    python3 \
    python-unversioned-command \
    python3-pyelftools \
    wget \
    lzop \
    "${OPENSSL_PACKAGES[@]}" \
    java-25-openjdk-devel \
    ImageMagick \
    schedtool \
    lz4 \
    lzip \
    vboot-utils \
    vim \
    libxcrypt-compat || {
    echo "Package installation failed" >&2
    exit 1
}

# The package libncurses5 is not available, so we need to hack our way by symlinking the required library.
sudo ln -s /usr/lib/libncurses.so.6 /usr/lib/libncurses.so.5
sudo ln -s /usr/lib/libncurses.so.6 /usr/lib/libtinfo.so.5
sudo ln -s /usr/lib64/libncurses.so.6 /usr/lib64/libncurses.so.5
sudo ln -s /usr/lib64/libncurses.so.6 /usr/lib64/libtinfo.so.5

# Repo
echo "Installing Git Repository Tool"
sudo curl --create-dirs -fL -o /usr/local/bin/repo https://storage.googleapis.com/git-repo-downloads/repo
sudo chmod a+rx /usr/local/bin/repo

echo -e "Setting up udev rules for ADB!"
sudo curl --create-dirs -fL -o /etc/udev/rules.d/51-android.rules https://raw.githubusercontent.com/M0Rf30/android-udev-rules/master/51-android.rules
sudo chmod 644 /etc/udev/rules.d/51-android.rules
sudo chown root /etc/udev/rules.d/51-android.rules
if [[ -S /run/udev/control ]] && command -v udevadm >/dev/null; then
    sudo udevadm control --reload-rules
else
    echo "udev is not running; skipping rules reload"
fi
