#!/bin/bash
set -e
IMAGE_NAME="challenge"
CONTAINER_NAME="my_challenge"
PORT=1337

echo "[+] Building Docker image..."
docker build -t "$IMAGE_NAME" .

echo "[+] Running container in foreground (press Ctrl+C to stop)..."
docker run -it --rm -p "$PORT":80 --name "$CONTAINER_NAME" "$IMAGE_NAME"

echo "[*] Container stopped and removed."
