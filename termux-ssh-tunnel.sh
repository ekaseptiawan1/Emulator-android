#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

LOCAL_PORT="${LOCAL_PORT:-8766}"
REMOTE_HOST="127.0.0.1"
REMOTE_PORT="8766"

printf '=== AndroidVM SSH Tunnel (Termux) ===\n'
printf 'Tunnel lokal: 127.0.0.1:%s -> VPS:%s:%s\n\n' "$LOCAL_PORT" "$REMOTE_HOST" "$REMOTE_PORT"

if ! command -v ssh >/dev/null 2>&1; then
  printf 'OpenSSH belum terpasang. Pasang dengan:\n  pkg update && pkg install openssh\n'
  exit 1
fi

read -r -p 'Masukkan akun dan alamat VPS (contoh: user@203.0.113.10): ' TARGET
if [[ -z "$TARGET" || "$TARGET" != *@* ]]; then
  printf 'Format tujuan tidak valid. Gunakan user@IP_VPS atau user@hostname.\n' >&2
  exit 1
fi

if command -v curl >/dev/null 2>&1 && curl --connect-timeout 1 --max-time 2 -sS "http://127.0.0.1:${LOCAL_PORT}/" >/dev/null 2>&1; then
  printf 'Port lokal %s tampaknya sudah digunakan. Ubah port dengan: LOCAL_PORT=8767 bash termux-ssh-tunnel.sh\n' "$LOCAL_PORT" >&2
  exit 1
fi

printf '\nMembuka SSH Tunnel. Pertama kali, periksa fingerprint host VPS sebelum menyetujuinya.\n'
printf 'Setelah tersambung, biarkan Termux tetap berjalan dan buka browser HP ke:\n'
printf '  http://127.0.0.1:%s\n\n' "$LOCAL_PORT"
printf 'Hentikan tunnel dengan Ctrl+C pada sesi Termux ini.\n\n'

exec ssh -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ServerAliveCountMax=3 \
  -N -L "127.0.0.1:${LOCAL_PORT}:${REMOTE_HOST}:${REMOTE_PORT}" "$TARGET"
