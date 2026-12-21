#!/usr/bin/env bash
cd "$(dirname "$0")"
if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1 && [ -f docker-compose.yml ]; then
  docker compose logs -f --tail=50
else
  tail -f bot.log
fi
