FROM itzg/minecraft-server:java17

# Official repo the Create Astral CurseForge modpack export is published to.
ARG MODPACK_REPO="Laskyyy/Create-Astral"
ENV MODPACK_REPO=${MODPACK_REPO}

# CurseForge slug for the same pack. AUTO_CURSEFORGE requires an identifying
# slug/page URL even when the actual zip is supplied locally (CF_MODPACK_ZIP);
# it does not trigger a CurseForge download by itself.
ARG CF_SLUG="create-astral"
ENV CF_SLUG=${CF_SLUG}

ENV EULA=FALSE
ENV TYPE=AUTO_CURSEFORGE
ENV MEMORY=4G

COPY entrypoint.sh /custom-entrypoint.sh
RUN chmod +x /custom-entrypoint.sh

ENTRYPOINT ["/custom-entrypoint.sh"]
