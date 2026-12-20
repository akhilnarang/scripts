#!/usr/bin/env bash

# Script to setup an android build environment for openSUSE.

# openSUSE Mirrors (https://github.com/Firstyear/mirrorsorcerer), not packaged for every release
if sudo zypper --ignore-unknown install -y mirrorsorcerer && rpm -q mirrorsorcerer >/dev/null 2>&1; then
    sudo systemctl enable --now mirrorsorcerer
fi

# Packages
sudo zypper install -y \
    android-tools \
    autoconf213 \
    bc \
    bison \
    bzip2 \
    ccache \
    clang \
    curl \
    flex \
    gawk \
    gpg2 \
    gperf \
    gcc-c++ \
    git \
    git-lfs \
    glibc-devel \
    ImageMagick \
    java-25-openjdk-devel \
    liblz4-1 \
    libncurses5 \
    libncurses6 \
    libpopt0 \
    'pkgconfig(openssl)' \
    libstdc++6\
    libX11-6 \
    libxml2-tools \
    libxslt1 \
    libX11-devel \
    libXrandr2 \
    lz4 \
    lzip \
    lzop \
    kernel-devel \
    maven \
    make \
    Mesa-libGL1 \
    Mesa-libGL-devel \
    mokutil \
    nano \
    ncurses-devel \
    openssl \
    opi \
    patch \
    perl-Digest-SHA1 \
    python3 \
    python-rpm-generators \
    python3-pyelftools \
    readline-devel \
    sha3sum \
    squashfs \
    vim \
    wget \
    wireguard-tools \
    xf86-video-intel \
    zip \
    'pkgconfig(zlib)' || {
    echo "Package installation failed" >&2
    exit 1
}

# Extras that are not packaged for every openSUSE release
sudo zypper --ignore-unknown install -y megatools neofetch screenfetch

# Devel Basis on OpenSUSE (https://darryldias.me/2020/devel-basis-on-opensuse-sle/)
sudo zypper install -y -t pattern devel_basis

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

# Set default editor
git config --global core.editor "nano"
