#!/usr/bin/env bash

# Build and install GNU make ${1} from source into /usr/local/bin
VERSION="${1:?}"

cd /tmp || exit 1
curl -fL -o "make-${VERSION}.tar.gz" "https://ftp.gnu.org/gnu/make/make-${VERSION}.tar.gz" || exit 1
tar xzf "make-${VERSION}.tar.gz" || exit 1
cd "make-${VERSION}" || exit 1
./configure || exit 1
bash ./build.sh || exit 1
sudo install ./make /usr/local/bin/make || exit 1
cd /tmp || exit 1
rm -rf "make-${VERSION}"{,.tar.gz}
/usr/local/bin/make --version | head -n1
