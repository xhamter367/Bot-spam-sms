#!/usr/bin/env bash
cd "$(dirname "$0")"
if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1 && [ -f docker-compose.yml ]; then
  docker compose stop
else
  systemctl stop otpbomb
fi
echo "==> Da dung."
