#!/usr/bin/env bash
# =====================================================================
#  OTP BOT - cai dat 1 lenh, chay 24/7 tren VPS (Ubuntu / Debian)
#
#    bash install.sh          -> tu chon cach chay (docker neu co, khong thi systemd)
#    bash install.sh --docker -> cai bang Docker (tu cai docker neu chua co)
#    bash install.sh --systemd-> cai bang python venv + systemd
#
#  Sau khi cai:
#    bash logs.sh     xem log truc tiep
#    bash stop.sh     dung bot
#    bash start.sh    chay lai bot
#    bash install.sh  chay lai = cap nhat code (giu nguyen data/)
# =====================================================================
set -e
cd "$(dirname "$0")"
DIR="$(pwd)"
SVC=otpbomb
MODE="${1:-auto}"

echo "==> Thu muc: $DIR"

# ---------- kiem tra cau hinh ----------
if [ ! -f bot.env ]; then
  echo "!! Khong thay bot.env"; exit 1
fi
if ! grep -qE '^BOT_TOKEN=[0-9]+:' bot.env; then
  echo "!! bot.env chua co BOT_TOKEN hop le (dang so:chuoi)"
  echo "   Mo bot.env sua dong BOT_TOKEN=... roi chay lai."
  exit 1
fi
mkdir -p data
[ -f data/data.json ] || echo '{}' > data/data.json

# ---------- docker ----------
if [ "$MODE" = "--docker" ] || [ "$MODE" = "auto" ]; then
  if ! command -v docker >/dev/null 2>&1; then
    if [ "$MODE" = "--docker" ]; then
      echo "==> Chua co Docker, dang cai..."
      curl -fsSL https://get.docker.com | sh
    fi
  fi
  if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
    echo "==> Chay bang Docker"
    docker compose up -d --build
    sleep 4
    echo "==> Trang thai:"
    docker compose ps
    echo
    echo "==> Log 15 dong cuoi:"
    docker compose logs --tail=15 || true
    echo
    echo "======================================================"
    echo " XONG. Bot dang chay 24/7, tu bat lai khi VPS reboot."
    echo " Xem log : bash logs.sh"
    echo " Dung    : bash stop.sh"
    echo "======================================================"
    exit 0
  fi
  if [ "$MODE" = "--docker" ]; then
    echo "!! Khong cai duoc Docker. Thu lai bang: bash install.sh --systemd"
    exit 1
  fi
  echo "==> Khong co Docker, chuyen sang python + systemd"
fi

# ---------- python + systemd ----------
echo "==> Chay bang python venv + systemd"
if ! command -v python3 >/dev/null 2>&1; then
  apt-get update -y && apt-get install -y python3 python3-venv python3-pip curl
fi
if [ ! -d venv ]; then
  python3 -m venv venv
fi
./venv/bin/pip install -q --upgrade pip
./venv/bin/pip install -q -r requirements.txt

cat > /etc/systemd/system/${SVC}.service <<UNIT
[Unit]
Description=OTP Bot
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=${DIR}
Environment=DATA_DIR=${DIR}/data
Environment=PYTHONUNBUFFERED=1
ExecStart=${DIR}/venv/bin/python3 -u ${DIR}/bot.py
Restart=always
RestartSec=5
StandardOutput=append:${DIR}/bot.log
StandardError=append:${DIR}/bot.log

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable ${SVC} >/dev/null 2>&1 || true
systemctl restart ${SVC}
sleep 4
systemctl --no-pager --lines=0 status ${SVC} || true
echo
echo "==> Log 15 dong cuoi:"
tail -n 15 "${DIR}/bot.log" 2>/dev/null || true
echo
echo "======================================================"
echo " XONG. Bot dang chay 24/7, tu bat lai khi VPS reboot."
echo " Xem log : bash logs.sh"
echo " Dung    : bash stop.sh"
echo "======================================================"
