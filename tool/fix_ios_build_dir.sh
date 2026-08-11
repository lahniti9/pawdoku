#!/usr/bin/env bash
# Flutter CodeSign fails on iCloud Drive paths with:
#   "resource fork, Finder information, or similar detritus not allowed"
# Point ./build at a local cache directory (outside Mobile Documents).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="${HOME}/Library/Caches/pawdoku-flutter-build"
mkdir -p "${CACHE}"
cd "${ROOT}"
if [[ -L build ]]; then
  ln -sfn "${CACHE}" build
elif [[ -d build ]]; then
  rm -rf build
  ln -sfn "${CACHE}" build
elif [[ -e build ]]; then
  echo "error: ./build exists and is not a directory/symlink" >&2
  exit 1
else
  ln -sfn "${CACHE}" build
fi
echo "build -> $(readlink build)"
