#!/bin/bash
set -euo pipefail

# Resolve and stage the modpack zip from the official GitHub repo's latest
# release, unless the caller already pinned one via CF_MODPACK_ZIP.
if [ -z "${CF_MODPACK_ZIP:-}" ]; then
  echo "Resolving latest release for ${MODPACK_REPO}..."
  download_url=$(curl -fsSL "https://api.github.com/repos/${MODPACK_REPO}/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*\.zip"' \
    | head -n1 \
    | sed -E 's/.*"(https[^"]+)"/\1/')

  if [ -z "$download_url" ]; then
    echo "Could not find a .zip release asset for ${MODPACK_REPO}." >&2
    exit 1
  fi

  echo "Downloading modpack: ${download_url}"
  mkdir -p /data/modpack
  curl -fsSL "$download_url" -o /data/modpack/modpack.zip

  export CF_MODPACK_ZIP=/data/modpack/modpack.zip
fi

exec /start
