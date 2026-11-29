#!/data/data/com.termux/files/usr/bin/bash
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
clear 2>/dev/null || true
echo "=== VM RESOURCE MONITOR ==="
echo "Snapshot perangkat (bukan metrik guest VM)"
echo
if [ -r /proc/meminfo ]; then
 awk '/MemTotal:/{t=$2}/MemAvailable:/{a=$2}END{printf "RAM total: %.1f MB\nRAM tersedia: %.1f MB\n",t/1024,a/1024}' /proc/meminfo
fi
echo
echo "Uptime:"
uptime 2>/dev/null || cat /proc/uptime 2>/dev/null || true
echo
echo "Storage AndroidVM:"
if [ -d "$BASE" ]; then df -h "$BASE" 2>/dev/null || du -sh "$BASE"; else echo "Folder belum ada."; fi
echo
echo "Proses QEMU (jika tersedia):"
if command -v ps >/dev/null 2>&1; then ps -A -o PID,USER,ARGS 2>/dev/null | grep -E '[q]emu(-system|-[a-z]+)?' || echo "Tidak ditemukan proses QEMU."; fi
echo
echo "Catatan sesi (PID record):"
if [ -d "$BASE/logs" ]; then
 for p in "$BASE"/logs/*.pid; do
  [ -f "$p" ] || continue
  name="${p##*/}"; name="${name%.pid}"
  pid="$(cat "$p" 2>/dev/null || true)"
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then echo "$name: PID $pid (proses hidup; guest belum terverifikasi)"; else echo "$name: PID record stale/tidak aktif"; fi
 done
else echo "Belum ada folder log/PID."; fi
echo
echo "Snapshot read-only. Angka RAM/CPU perangkat tidak menggambarkan guest VM secara langsung."
