#!/bin/bash
set -e

SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$SERVER_DIR/backups"
DATA_DIR="$SERVER_DIR/data"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "Starting Hot Backup..."

# 1. Force Save & Disable Auto-Save (to prevent corruption during copy)
echo "Syncing to disk..."
docker exec mc-server rcon-cli save-off
docker exec mc-server rcon-cli save-all
sleep 2 # Give it a moment to flush

# 2. Create Archive
echo "Compressing data..."
tar -czf "$BACKUP_FILE" -C "$SERVER_DIR" data

# 3. Re-enable Auto-Save
echo "Re-enabling auto-save..."
docker exec mc-server rcon-cli save-on

echo "Backup created: $BACKUP_FILE"

# 4. Cleanup (Keep last 7 days)
echo "Cleaning up old backups (older than 7 days)..."
find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +7 -delete
echo "Done."
