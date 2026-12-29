#!/usr/bin/env bash
# Writes SHA256SUMS for the version that the Dockerfile names. Compare the sums with https://nixos.org/download before you commit.
set -euo pipefail
cd "$(dirname "$0")"
version="$(sed -n 's|^FROM nixos/nix:||p' Dockerfile)"
for machine in x86_64 aarch64; do
  file="nix-$version-$machine-linux.tar.xz"
  echo "$(curl -fsSL "https://releases.nixos.org/nix/nix-$version/$file" | sha256sum | cut -d' ' -f1)  $file"
done >SHA256SUMS.new
mv SHA256SUMS.new SHA256SUMS
cat SHA256SUMS
