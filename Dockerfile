FROM eclipse-temurin:17-jre

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

# Default server zip URL (can be overridden at build or run time).
# Uses the project's GitHub releases `latest` download as a sensible default.
ARG SERVER_ZIP_URL="https://github.com/Laskyyy/Create-Astral/releases/latest/download/Create-Astral-server.zip"
ENV SERVER_ZIP_URL=${SERVER_ZIP_URL}

# Copy local server helper scripts and overrides (if present in the build context)
COPY server/ /server/
COPY out/overrides /server/overrides

# Entrypoint will handle EULA, runtime download if needed, and starting the server
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh /server/startmc.sh || true

VOLUME ["/server/world","/server/config","/server/mods","/server/logs"]
EXPOSE 25565

ENV EULA=false
ENV SERVER_ZIP_URL=${SERVER_ZIP_URL}

ENTRYPOINT ["/entrypoint.sh"]
