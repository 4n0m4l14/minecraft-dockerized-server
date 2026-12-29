#!/bin/bash
set -e

SERVICE_NAME="minecraft-server"
SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Check if running via Docker Compose
if command -v docker-compose &> /dev/null; then
    COMPOSE_CMD="docker-compose"
elif docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    echo "Error: Docker Compose not found."
    exit 1
fi

echo "Initiating shutdown sequence..."

# Check if managed by systemd
if systemctl --user is-active --quiet "$SERVICE_NAME"; then
    echo "=========================================="
    echo "WARNING: The server is currently managed by the systemd service '$SERVICE_NAME'."
    echo "If you stop the container manually, the service might attempt to restart it."
    echo "=========================================="
    read -p "Do you want to STOP and DISABLE the systemd service? (Prevents auto-start on boot) (y/N) " confirm
    
    if [[ $confirm == [yY] || $confirm == [yY][eE][sS] ]]; then
        echo "Stopping systemd service..."
        systemctl --user stop "$SERVICE_NAME"
        echo "Disabling systemd service..."
        systemctl --user disable "$SERVICE_NAME"
        echo "Service stopped and disabled."
        exit 0
    else
        echo "Skipping service stop. Proceeding to stop container directly..."
        echo "Note: The service may restart the container automatically."
    fi
fi

# Fallback/Direct Stop
echo "Stopping Minecraft server container..."
cd "$SERVER_DIR"
$COMPOSE_CMD down

echo "Server stopped."
