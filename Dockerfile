FROM itzg/minecraft-server:java17

# Official repo the Create Astral CurseForge modpack export is published to.
ARG MODPACK_REPO="Laskyyy/Create-Astral"
ENV MODPACK_REPO=${MODPACK_REPO}

ENV EULA=FALSE
ENV TYPE=AUTO_CURSEFORGE
ENV MEMORY=4G

COPY entrypoint.sh /custom-entrypoint.sh
RUN chmod +x /custom-entrypoint.sh

ENTRYPOINT ["/custom-entrypoint.sh"]
