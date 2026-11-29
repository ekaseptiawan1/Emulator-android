#!/usr/bin/env bash
set -euo pipefail
BASE="${ANDROIDVM_HOME:-/var/lib/AndroidVM}"
SERVER="${PROJECT_DIR:-/opt/Emulator-android}/gui-server.py"
command -v python3 >/dev/null || { echo "Python3 belum tersedia."; exit 1; }
[ -f "$SERVER" ] || { echo "gui-server.py tidak ditemukan: $SERVER"; exit 1; }
export ANDROIDVM_HOME="$BASE"
export GUI_HOST="${GUI_HOST:-127.0.0.1}"
export GUI_PORT="${GUI_PORT:-8766}"
echo "Cloud GUI bind lokal: http://127.0.0.1:$GUI_PORT"
echo "Tidak bind ke IP publik."
exec python3 "$SERVER"
