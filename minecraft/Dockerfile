# Paper (Minecraft) server image: small, non-root, health-checked.
FROM eclipse-temurin:21-jre-jammy

RUN apt-get update \
 && apt-get install -y --no-install-recommends curl jq tini \
 && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 --shell /usr/sbin/nologin minecraft \
 && mkdir -p /data && chown minecraft:minecraft /data

COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER minecraft
WORKDIR /data
VOLUME /data
EXPOSE 25565

ENV MC_VERSION=1.21.4 \
    MEMORY=2G \
    EULA=false

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
  CMD bash -c 'exec 3<>/dev/tcp/127.0.0.1/25565' || exit 1

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
