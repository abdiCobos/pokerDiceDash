#!/bin/bash
# Builds the Linux release and packs dist/PokerDiceDash-<version>-linux-x64.tar.gz
# (folder PokerDiceDash/ with the game, LEEME.txt and LICENSE.txt). Run on Linux or WSL
# from the repository root. The binary needs glibc 2.34+ (Debian 12, Ubuntu 22.04 or newer).
set -euo pipefail
cd "$(dirname "$0")/../.."
FLUTTER=${FLUTTER:-flutter}
version=$(grep -oP '^version:\s*\K[0-9.]+' pubspec.yaml)
name="PokerDiceDash-$version-linux-x64"

"$FLUTTER" build linux --release

stage=$(mktemp -d)
mkdir "$stage/PokerDiceDash"
cp -r build/linux/x64/release/bundle/. "$stage/PokerDiceDash/"
cp linux/packaging/LEEME.txt "$stage/PokerDiceDash/LEEME.txt"
cp LICENSE "$stage/PokerDiceDash/LICENSE.txt"
mkdir -p dist
tar -C "$stage" -czf "dist/$name.tar.gz" PokerDiceDash
rm -rf "$stage"
echo "Paquete: dist/$name.tar.gz"
