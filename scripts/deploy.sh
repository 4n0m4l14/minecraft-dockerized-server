#!/bin/bash
set -e

# Configuration
# Dynamically find the project root (one level up from this script)
SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE_NAME="minecraft-server"
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"

# 1. Check Prerequisites
if ! command -v docker &> /dev/null; then
    echo "Error: Docker not found."
    echo "Please install Docker and add your user to the 'docker' group."
    exit 1
fi

# Detect Docker Compose (Plugin vs Standalone)
if docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
    # Ensure absolute path for systemd (e.g., /usr/bin/docker compose)
    COMPOSE_KV="$(command -v docker) compose"
    echo "Found 'docker compose' (Plugin)."
elif command -v docker-compose &> /dev/null; then
    COMPOSE_CMD="docker-compose"
    # Ensure absolute path for systemd
    COMPOSE_KV=$(command -v docker-compose)
    echo "Found 'docker-compose' (Standalone)."
else
    echo "Error: Neither 'docker compose' nor 'docker-compose' found."
    exit 1
fi

# Check if user can run docker without sudo
if ! docker info &> /dev/null; then
    echo "Error: Cannot run docker commands."
    echo "Ensure your user is in the 'docker' group: sudo usermod -aG docker \$USER"
    echo "Then log out and back in."
    exit 1
fi

echo "Deploying Minecraft Server (Non-Root Side)..."
echo "Project Root: $SERVER_DIR"

# 2. Setup Directories
mkdir -p "$SERVER_DIR"/{data,mods,config}

# 3. Pull Images
echo "Pulling latest images (supports ARM64/AMD64)..."
cd "$SERVER_DIR"
$COMPOSE_CMD pull

echo "Starting server container..."
$COMPOSE_CMD up -d

# 4. Install User Service
echo "Installing systemd user service..."
mkdir -p "$SYSTEMD_USER_DIR"

echo "Copying service file to $SYSTEMD_USER_DIR..."
# Copy and patch the service file based on detected command and path
cp -v "$SERVER_DIR/services/$SERVICE_NAME.service" "$SYSTEMD_USER_DIR/"

# Rewrite ExecStart/ExecStop with the actual command detected
echo "Patching service file with command: $COMPOSE_KV"
sed -i "s|ExecStart=.*|ExecStart=$COMPOSE_KV up|g" "$SYSTEMD_USER_DIR/$SERVICE_NAME.service"
sed -i "s|ExecStop=.*|ExecStop=$COMPOSE_KV down|g" "$SYSTEMD_USER_DIR/$SERVICE_NAME.service"
# Rewrite WorkingDirectory to the actual dynamic path
echo "Patching service file with working directory: $SERVER_DIR"
sed -i "s|WorkingDirectory=.*|WorkingDirectory=$SERVER_DIR|g" "$SYSTEMD_USER_DIR/$SERVICE_NAME.service"

# Reload user daemon and enable service
systemctl --user daemon-reload
systemctl --user enable --now "$SERVICE_NAME"

echo "===================================================="
echo "Deployment Complete!"
echo "Server is running on port 25500."
echo "Service is enabled as a User Service."
echo ""
echo "IMPORTANT: To ensure the server restarts on boot independent of your login,"
echo "you must enable lingering for your user. Run this command (requires sudo):"
echo "  sudo loginctl enable-linger $USER"
echo "===================================================="
