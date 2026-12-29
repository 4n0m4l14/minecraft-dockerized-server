#!/bin/bash
# Usage: ./pregen_chunks.sh [radius] [center_x] [center_z]
RADIUS=${1:-2000}
CENTER_X=${2:-0}
CENTER_Z=${3:-0}

echo "Setting Chunky center to ($CENTER_X, $CENTER_Z) and radius to $RADIUS..."
docker exec mc-server rcon-cli chunky center "$CENTER_X" "$CENTER_Z"
docker exec mc-server rcon-cli chunky radius "$RADIUS"

echo "Starting pre-generation..."
docker exec mc-server rcon-cli chunky start

echo "Pre-generation started! This process runs in the background."
echo "To check progress, run: docker exec mc-server rcon-cli chunky progress"
echo "To pause, run: docker exec mc-server rcon-cli chunky pause"
