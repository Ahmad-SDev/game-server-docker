# game-server-docker

Production-style Docker setup for game servers, based on how I run game hosting at MAHosting. Starts with **Minecraft (Paper)**.

## Why it is built this way

| Concern | How it is handled |
|---|---|
| Security | Runs as a non-root user, all Linux capabilities dropped, `no-new-privileges` |
| Updates | Downloads the latest Paper build for `MC_VERSION` on start, removes old jars |
| Performance | Aikar's G1GC flags, `-Xms = -Xmx` so the heap never resizes mid-game |
| Reliability | `tini` as PID 1, 60 s stop grace so the world saves, TCP health check |
| Limits | CPU and memory caps per container, so one server cannot starve a node |
| Logs | Rotated at 10 MB x 3, so a chatty server cannot fill the disk |

## Run it

```bash
git clone https://github.com/Ahmad-SDev/game-server-docker
cd game-server-docker
docker compose up -d --build
docker compose logs -f minecraft
```

Change `MC_VERSION` and `MEMORY` in `docker-compose.yml`. World data lives in the `minecraft-data` Docker volume (`docker volume inspect game-server-docker_minecraft-data`).

Setting `EULA: "true"` means you accept the [Minecraft EULA](https://aka.ms/MinecraftEULA).

## License

MIT
