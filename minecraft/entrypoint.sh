#!/usr/bin/env bash
# Downloads the requested Paper build on first start (or when MC_VERSION changes),
# accepts the EULA only if asked to, and runs the server with tuned JVM flags.
set -euo pipefail

cd /data

if [[ "${EULA,,}" != "true" ]]; then
  echo "Set EULA=true to accept the Minecraft EULA (https://aka.ms/MinecraftEULA)." >&2
  exit 1
fi
echo "eula=true" > eula.txt

JAR="paper-${MC_VERSION}.jar"
if [[ ! -f "$JAR" ]]; then
  echo "Fetching latest Paper build for ${MC_VERSION}..."
  api="https://fill.papermc.io/v3/projects/paper/versions/${MC_VERSION}/builds/latest"
  url="$(curl -fsSL -A "game-server-docker" "$api" | jq -r '.downloads["server:default"].url')"
  [[ -n "$url" && "$url" != "null" ]] || { echo "No Paper build found for ${MC_VERSION}" >&2; exit 1; }
  curl -fsSL -A "game-server-docker" -o "$JAR.part" "$url"
  mv "$JAR.part" "$JAR"
  find . -maxdepth 1 -name 'paper-*.jar' ! -name "$JAR" -delete
fi

# Aikar's G1GC flags: steady tick times under load.
exec java -Xms"$MEMORY" -Xmx"$MEMORY" \
  -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 \
  -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch \
  -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M \
  -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 \
  -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 \
  -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 \
  -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 \
  -jar "$JAR" --nogui
