#!/usr/bin/env bash

# Copyright (C) 2018 Harsh 'MSF Jarvis' Shandilya
# Copyright (C) 2018 Akhil Narang
# SPDX-License-Identifier: GPL-3.0-only

# Script to setup an AOSP Build environment on Ubuntu and Linux Mint

set -e
set -o pipefail

# The distribution's make is used when it is at least MIN_MAKE_VERSION (every supported
# Ubuntu/Debian release ships 4.3 or newer, and AOSP builds with its own prebuilt make);
# anything older is replaced with LATEST_MAKE_VERSION built from source.
MIN_MAKE_VERSION="4.3"
LATEST_MAKE_VERSION="4.4.1"
UBUNTU_16_PACKAGES=(libesd0-dev)
UBUNTU_20_PACKAGES=(python-is-python3)
PACKAGES=()
NCURSES_PACKAGES=(lib32ncurses5-dev libtinfo5 libncurses5-dev ncurses-dev)
PYTHON_PACKAGES=(python2.7 python-all-dev)
XML_PACKAGES=(libxml2)
COMPRESSION_PACKAGES=('^liblz4-.*' '^liblzma.*' '^lzma.*')

# A broken third-party source should not stop the whole setup.
sudo apt update || echo "warning: apt update reported errors, continuing"

# Only lsb_release is needed for distribution detection.
sudo apt install lsb-release -y

LSB_RELEASE="$(lsb_release -d | cut -d ':' -f 2 | sed -e 's/^[[:space:]]*//')"

# Ask APT whether a set of packages can actually be installed together, rather than
# going by the distribution name, so derivatives (Linux Mint, Pop!_OS, ...) and new
# releases are handled too. This also copes with sources from an older release
# added by hand (e.g. jammy-security on noble for libtinfo5), where a package
# exists but its dependencies cannot be met. Simulation needs no root.
installable() {
    apt-get install -s "$@" >/dev/null 2>&1
}

# python2 is gone from Ubuntu 23.04+ and Debian 12+.
if ! installable "${PYTHON_PACKAGES[@]}"; then
    PYTHON_PACKAGES=(python3 python3-all-dev python-is-python3)
fi

# Ubuntu 24.04+ and Debian 13+ no longer ship the ncurses5 packages.
if ! installable "${NCURSES_PACKAGES[@]}"; then
    NCURSES_PACKAGES=(lib32ncurses-dev libtinfo6 libncurses-dev)
    # Let APT select the matching runtime library via the development package.
    XML_PACKAGES=(libxml2-dev)
    # liblz4-tool, which provided the lz4 binary, is gone from Ubuntu 25.04 onwards.
    COMPRESSION_PACKAGES=(liblz4-dev lz4 liblzma-dev lzma)
elif [[ ${LSB_RELEASE} =~ "Mint 18" || ${LSB_RELEASE} =~ "Ubuntu 16" ]]; then
    PACKAGES=("${UBUNTU_16_PACKAGES[@]}")
elif [[ ${LSB_RELEASE} =~ "Ubuntu 20" || ${LSB_RELEASE} =~ "Ubuntu 21" || ${LSB_RELEASE} =~ "Ubuntu 22" || ${LSB_RELEASE} =~ 'Pop!_OS 2' ]]; then
    PACKAGES=("${UBUNTU_20_PACKAGES[@]}")
fi

# Prebuilts in older trees link against libncurses.so.5; install its runtime
# wherever the release still packages it.
if installable libncurses5; then
    PACKAGES+=(libncurses5)
fi

sudo DEBIAN_FRONTEND=noninteractive \
    apt install \
    adb autoconf automake bc bison build-essential \
    ccache clang cmake cpio curl expat fastboot flex g++ \
    g++-multilib gawk gcc gcc-multilib git git-lfs gnupg gperf \
    htop imagemagick "${NCURSES_PACKAGES[@]}" lib32z1-dev libc6-dev libcap-dev \
    libexpat1-dev libgmp-dev "${COMPRESSION_PACKAGES[@]}" libmpc-dev libmpfr-dev \
    libsdl1.2-dev libssl-dev libtool "${XML_PACKAGES[@]}" libxml2-utils lzop \
    maven ncftp patch patchelf pkg-config pngcrush \
    pngquant "${PYTHON_PACKAGES[@]}" python3-pyelftools re2c schedtool squashfs-tools subversion \
    texinfo unzip w3m xsltproc zip zlib1g-dev lzip \
    libxml-simple-perl libswitch-perl apt-utils rsync \
    "${PACKAGES[@]}" -y

echo -e "Installing GitHub CLI"
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update || echo "warning: apt update reported errors, continuing"
sudo apt install -y gh || echo "warning: could not install the GitHub CLI, continuing"

echo -e "Setting up udev rules for adb!"
sudo curl --create-dirs -L -o /etc/udev/rules.d/51-android.rules https://raw.githubusercontent.com/M0Rf30/android-udev-rules/master/51-android.rules
sudo chmod 644 /etc/udev/rules.d/51-android.rules
sudo chown root /etc/udev/rules.d/51-android.rules
if [[ -S /run/udev/control ]] && command -v udevadm >/dev/null; then
    sudo udevadm control --reload-rules
else
    echo "udev is not running; skipping rules reload"
fi

if [[ "$(command -v make)" ]]; then
    makeversion="$(make -v | awk 'NR == 1 {print $3}')"
    if ! printf '%s\n' "${MIN_MAKE_VERSION}" "${makeversion}" | sort -V -C; then
        echo "Installing make ${LATEST_MAKE_VERSION} instead of ${makeversion}"
        bash "$(dirname "$0")"/make.sh "${LATEST_MAKE_VERSION}" ||
            echo "warning: building make ${LATEST_MAKE_VERSION} failed, keeping ${makeversion}"
    else
        echo "make ${makeversion} is new enough, using it"
    fi
fi

echo "Installing repo"
sudo curl --create-dirs -fL -o /usr/local/bin/repo https://storage.googleapis.com/git-repo-downloads/repo
sudo chmod a+rx /usr/local/bin/repo
