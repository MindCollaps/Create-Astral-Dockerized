#!/bin/bash
set -euo pipefail

# Accept EULA when env EULA=true
if [ "${EULA:-false}" = "true" ]; then
  echo "eula=true" > eula.txt
else
  if [ ! -f eula.txt ]; then
    echo "eula=false" > eula.txt
    echo "EULA not accepted. Set EULA=true to accept the Minecraft EULA." >&2
  fi
fi

# If no server jar exists, download a server zip at runtime (default SERVER_ZIP_URL used)
if [ ! -f server.jar ]; then
  if [ -n "${SERVER_ZIP_URL:-}" ]; then
    echo "Downloading server zip from: ${SERVER_ZIP_URL}"
    curl -L "${SERVER_ZIP_URL}" -o /tmp/server.zip
    mkdir -p /tmp/server_unpack
    unzip -o /tmp/server.zip -d /tmp/server_unpack
    rm -f /tmp/server.zip

    # Try to locate a server jar inside the unpacked zip
    mapfile -t jars < <(find /tmp/server_unpack -type f -iname "*server*.jar" -print)
    if [ ${#jars[@]} -eq 0 ]; then
      # fallback: any jar files
      mapfile -t jars < <(find /tmp/server_unpack -type f -iname "*.jar" -print)
    fi

    if [ ${#jars[@]} -eq 0 ]; then
      echo "No .jar files found inside downloaded archive." >&2
      exit 1
    fi

    # Prefer a file named exactly server.jar or containing 'server'
    chosen=""
    for j in "${jars[@]}"; do
      base=$(basename "$j" | tr '[:upper:]' '[:lower:]')
      if [ "$base" = "server.jar" ] || [[ "$base" == *server* ]]; then
        chosen="$j"
        break
      fi
    done

    # If still not chosen, pick the largest jar
    if [ -z "$chosen" ]; then
      chosen=$(printf "%s
" "${jars[@]}" | xargs -I{} stat -c "%s %n" {} | sort -nr | head -n1 | cut -d' ' -f2-)
    fi

    if [ -z "$chosen" ]; then
      echo "Failed to select a server jar from the archive." >&2
      exit 1
    fi

    echo "Using jar: $chosen"
    cp "$chosen" ./server.jar
    # copy other files (optional) if server distribution puts files in a subfolder
    shopt -s dotglob
    cp -r /tmp/server_unpack/* / || true
    shopt -u dotglob
    rm -rf /tmp/server_unpack
  else
    echo "No server.jar found and SERVER_ZIP_URL not provided." >&2
    echo "Provide a server zip in the build context or set the SERVER_ZIP_URL env var." >&2
    exit 1
  fi
fi

exec /server/startmc.sh
