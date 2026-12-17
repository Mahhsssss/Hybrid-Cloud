#!/bin/bash
set -e
MODE="$1"
[ -f security-rules.yaml ] || { echo "ERROR: security-rules.yaml missing"; exit 1; }

sudo ufw allow OpenSSH >/dev/null
sudo ufw --force enable >/dev/null

if [ "$MODE" = "public" ]; then
    sudo ufw allow 80/tcp
else
    sudo ufw deny 80/tcp
fi

sudo ufw allow 8080/tcp
sudo ufw status
