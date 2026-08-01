Create Astral - Docker instructions


Build image (the image defaults to downloading the server zip from the project's GitHub releases `latest`):

```
docker build -t create-astral:latest .
```

To override the server zip at build time:

```
docker build --build-arg SERVER_ZIP_URL="<DIRECT_SERVER_ZIP_URL>" -t create-astral:latest .
```

Or provide a different `SERVER_ZIP_URL` at runtime (container will download that URL on start):

```
docker run -e SERVER_ZIP_URL="<DIRECT_SERVER_ZIP_URL>" -e EULA=true -p 25565:25565 -v $(pwd)/server/world:/server/world create-astral:latest
```

Notes:
- The image copies `out/overrides` into the server folder so pack overrides are included if present in the repository.
- Set `EULA=true` to accept the Minecraft EULA automatically.
- Expose and mount volumes for `world`, `config`, and `mods` to persist data.
