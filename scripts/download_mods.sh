#!/bin/bash
# Mods are automatically managed by the Docker container via MODRINTH_PROJECTS env var.
# Running this script will force a re-download of mods on next restart by clearing the mods directory.

echo "Mods are configured in docker-compose.yml (MODRINTH_PROJECTS)."
read -p "Do you want to clear the current mods folder to force re-download on next start? (y/N) " confirm
if [[ $confirm == [yY] || $confirm == [yY][eE][sS] ]]; then
    echo "Removing the following files from mods directory:"
    ls -R ../mods/
    rm -rfv ../mods/*
    echo "Mods folder cleared. Restart the server to re-download."
else
    echo "Cancelled."
fi
