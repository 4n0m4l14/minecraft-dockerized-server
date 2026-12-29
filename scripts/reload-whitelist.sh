#!/bin/bash
# Reloads the whitelist on the running server
docker exec mc-server rcon-cli whitelist reload
echo "Whitelist reloaded!"
