#!/bin/bash
# usage: ./apply-ufw.sh <public|private>
set -e
MODE="$1"
[ "$MODE" = "public" ] || [ "$MODE" = "private" ] || { echo "usage: $0 public|private"; exit 1; }

# validate the rules file exists
[ -f security-rules.yaml ] || { echo "security-rules.yaml missing"; exit 1; }

sudo ufw allow OpenSSH >/dev/null 2>&1
sudo ufw --force enable >/dev/null 2>&1

# common rules (22, 8080)
grep -A3 'common:' security-rules.yaml | grep 'port:' | awk '{print $2}' | \
  while read p; do sudo ufw allow "$p/tcp" >/dev/null 2>&1; done

# mode-specific
if [ "$MODE" = "public" ]; then
  grep -A3 'public:' security-rules.yaml | grep 'port:' | awk '{print $2}' | \
    while read p; do sudo ufw allow "$p/tcp" >/dev/null 2>&1; done
  sudo ufw delete deny 80/tcp >/dev/null 2>&1 || true
else
  sudo ufw deny 80/tcp >/dev/null 2>&1
fi

sudo ufw status
