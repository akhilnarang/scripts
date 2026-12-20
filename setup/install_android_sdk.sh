#!/usr/bin/env bash

# Copyright (C) Harsh Shandilya <me@msfjarvis.dev>
# SPDX-License-Identifier: GPL-3.0-only

# Installs the Android SDK command-line tools and the packages listed in
# android-sdk-minimal.txt into ~/Android/Sdk. Needs Java 17 or newer.

CUR_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
SDK_TOOLS=commandlinetools-linux-17093898_latest.zip
SDK_DIR="${HOME:?}/Android/Sdk"

command -v java > /dev/null || {
    echo "Install a JDK (17 or newer) first, e.g. openjdk-21-jdk-headless"
    exit 1
}

TMP_DIR="$(mktemp -d)" || exit 1
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Installing Android SDK into ${SDK_DIR}"
mkdir -p "${SDK_DIR}"
wget -q https://dl.google.com/android/repository/"${SDK_TOOLS}" -O "${TMP_DIR}"/tools.zip || exit 1
unzip -q "${TMP_DIR}"/tools.zip -d "${TMP_DIR}" || exit 1

# The downloaded sdkmanager installs cmdline-tools;latest (from the package list)
# into the SDK, which is the copy to use from then on.
SDKMANAGER=("${TMP_DIR}"/cmdline-tools/bin/sdkmanager --sdk_root="${SDK_DIR}")
"${SDKMANAGER[@]}" --package_file="${CUR_DIR}"/android-sdk-minimal.txt || exit 1

echo "Done. sdkmanager is at ${SDK_DIR}/cmdline-tools/latest/bin/sdkmanager"
