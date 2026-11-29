#!/usr/bin/env bash
set -Eeuo pipefail

SERVICE="androidvm-dashboard"
HOST="127.0.0.1"
PORT="8766"
ENV_FILE="/etc/androidvm-dashboard.env"
FAIL=0

pass() { printf '[OK] %s\n' "$1"; }
warn() { printf '[PERIKSA] %s\n' "$1"; }
fail() { printf '[GAGAL] %s\n' "$1"; FAIL=1; }

printf '=== Pemeriksaan keamanan AndroidVM Cloud ===\n'

if systemctl is-active --quiet "$SERVICE"; then
  pass "Service $SERVICE aktif"
else
  fail "Service $SERVICE tidak aktif"
fi

if command -v ss >/dev/null 2>&1; then
  LISTENERS="$(ss -ltnH 2>/dev/null || true)"
  if printf '%s\n' "$LISTENERS" | grep -Eq "127\\.0\\.0\\.1:${PORT}([[:space:]]|$)|\\[::1\\]:${PORT}([[:space:]]|$)"; then
    pass "Port $PORT terikat ke loopback"
  else
    fail "Tidak ditemukan listener loopback pada port $PORT"
  fi
  if printf '%s\n' "$LISTENERS" | grep -Eq "0\\.0\\.0\\.0:${PORT}([[:space:]]|$)|\\*:${PORT}([[:space:]]|$)|\\[::\\]:${PORT}([[:space:]]|$)"; then
    fail "Port $PORT tampak terikat ke semua antarmuka; jangan lanjutkan publikasi"
  fi
else
  warn "Perintah ss tidak tersedia; pemeriksaan alamat listener dilewati"
fi

if [[ -f "$ENV_FILE" ]]; then
  MODE="$(stat -c '%a' "$ENV_FILE" 2>/dev/null || true)"
  if [[ "$MODE" == "640" ]]; then
    pass "File kredensial ada dengan mode 640"
  else
    fail "Mode $ENV_FILE adalah '${MODE:-tidak diketahui}', seharusnya 640"
  fi
else
  fail "File kredensial $ENV_FILE tidak ditemukan"
fi

if command -v curl >/dev/null 2>&1; then
  CODE="$(curl --connect-timeout 3 --max-time 5 -sS -o /dev/null -w '%{http_code}' "http://${HOST}:${PORT}/" || true)"
  if [[ "$CODE" == "401" ]]; then
    pass "Dashboard meminta autentikasi (HTTP 401 tanpa kredensial)"
  elif [[ "$CODE" == "000" ]]; then
    fail "Dashboard tidak dapat dijangkau pada ${HOST}:${PORT}"
  else
    fail "Respons tanpa login adalah HTTP ${CODE:-tidak diketahui}; seharusnya 401"
  fi
else
  warn "curl tidak tersedia; tes autentikasi HTTP dilewati"
fi

printf '\n'
if [[ "$FAIL" -eq 0 ]]; then
  printf 'Hasil: pemeriksaan dasar selesai. Ini bukan audit keamanan penuh.\n'
else
  printf 'Hasil: ada pemeriksaan gagal. Jangan buka dashboard ke internet.\n'
  exit 1
fi
