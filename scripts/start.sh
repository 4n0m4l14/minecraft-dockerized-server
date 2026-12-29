#!/bin/bash
set -e

SERVICE_NAME="minecraft-server"

echo "Starting Minecraft Server via Systemd..."

# Check if service exists
if ! systemctl --user list-unit-files "$SERVICE_NAME.service" &> /dev/null; then
    echo "Error: Service '$SERVICE_NAME' not found."
    echo "Please run ./scripts/deploy.sh first to install the service."
    exit 1
fi

echo "Enabling service (auto-start on boot)..."
systemctl --user enable "$SERVICE_NAME"

echo "Starting service..."
systemctl --user start "$SERVICE_NAME"

echo "Service started."
echo "Check status directly: systemctl --user status $SERVICE_NAME"
echo "Follow logs: docker compose logs -f (or docker-compose logs -f)"
