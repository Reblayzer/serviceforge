#!/usr/bin/env bash
# Container smoke check: build the service image, run it, and confirm the
# liveness and readiness endpoints answer. Used locally and, later, by the
# PowerShell CLI's Test-PlatformService command.
set -euo pipefail

SERVICE_DIR="${1:-src/ServiceForge.Service}"
IMAGE="serviceforge-smoke:latest"
NAME="serviceforge-smoke"
PORT="${PORT:-8080}"

cleanup() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "==> building image from $SERVICE_DIR"
docker build -t "$IMAGE" "$SERVICE_DIR"

echo "==> starting container on port $PORT"
docker run -d --name "$NAME" -p "$PORT:8080" "$IMAGE" >/dev/null

echo "==> waiting for /healthz"
for i in $(seq 1 30); do
  if curl -fsS "http://localhost:$PORT/healthz" >/dev/null 2>&1; then
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "FAIL: /healthz did not come up in time"
    docker logs "$NAME" || true
    exit 1
  fi
  sleep 1
done

health=$(curl -fsS "http://localhost:$PORT/healthz")
ready=$(curl -fsS "http://localhost:$PORT/readyz")

echo "    /healthz -> $health"
echo "    /readyz  -> $ready"

if [ "$health" = "Healthy" ] && [ "$ready" = "Healthy" ]; then
  echo "PASS: container is live and ready"
else
  echo "FAIL: unexpected health output"
  exit 1
fi
