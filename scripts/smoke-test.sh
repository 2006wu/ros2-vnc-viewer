#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
compose=(docker compose -p ros2-vnc-smoke -f "$root/docker/docker-compose.yaml")
"${compose[@]}" config --quiet
"${compose[@]}" build
image="$("${compose[@]}" config --images)"
container="$(docker run --rm -d --platform linux/amd64 -p 127.0.0.1::5901 -e VNC_PASSWORD=smoke-test "$image")"

cleanup() {
  if [[ $? != 0 ]]; then docker logs "$container" >&2 || true; fi
  docker rm -f "$container" >/dev/null 2>&1 || true
}
trap cleanup EXIT

python3 - "$(docker port "$container" 5901/tcp)" <<'PY'
import socket
import sys
import time

host, port = sys.argv[1].rsplit(":", 1)
for _ in range(30):
    try:
        with socket.create_connection((host, int(port)), timeout=2) as connection:
            if connection.makefile("rb").readline().startswith(b"RFB "):
                print("PASS: TigerVNC handshake on the loopback port")
                break
    except OSError:
        pass
    time.sleep(1)
else:
    raise SystemExit("TigerVNC did not accept an RFB connection")
PY

docker exec "$container" bash -ec '
  source /opt/ros/humble/setup.bash
  timeout 10s rviz2 >/tmp/rviz-smoke.log 2>&1 || {
    status=$?
    if [ "$status" -ne 124 ]; then
      cat /tmp/rviz-smoke.log >&2
      exit "$status"
    fi
  }
  grep -F "OpenGl version" /tmp/rviz-smoke.log
'
