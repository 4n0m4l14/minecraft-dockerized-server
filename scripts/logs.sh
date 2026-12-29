#!/bin/bash
SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SERVER_DIR"

if docker compose version &> /dev/null; then
    docker compose logs -f
elif command -v docker-compose &> /dev/null; then
    docker-compose logs -f
else
    echo "Docker Compose not found."
fi
