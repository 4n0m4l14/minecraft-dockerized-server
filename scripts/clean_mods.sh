#!/bin/bash
set -e

SERVER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODS_DIR="$SERVER_DIR/mods"

echo "Cleaning up old mods..."

if [ -d "$MODS_DIR" ]; then
    echo "Scanning for Valkyrien Skies and Eureka jars..."
    # using -print before -delete to show what is being removed
    find "$MODS_DIR" -name "*valkyrien*" -print -delete
    find "$MODS_DIR" -name "*eureka*" -print -delete
    echo "Cleanup complete."
else
    echo "Mods directory not found at $MODS_DIR. Skipping cleanup."
fi

# Also clear the mod download cache/state if possible, but the container handles this on restart.
echo "Please restart the server to download new mods:"
echo "./scripts/deploy.sh"
