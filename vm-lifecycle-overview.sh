#!/data/data/com.termux/files/usr/bin/bash
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"
LOG_DIR="$BASE/logs"
echo "=== VM LIFECYCLE OVERVIEW (READ-ONLY) ==="
echo "Profil | konfigurasi | disk | catatan proses"
echo
if [ ! -d "$VM_DIR" ]; then echo "Folder profil belum ada."; exit 0; fi
found=0
for d in "$VM_DIR"/*; do
 [ -d "$d" ] && [ -f "$d/config" ] || continue
 found=1
 name="$(basename "$d")"
 # shellcheck disable=SC1090
 source "$d/config"
 printf '\n--- %s ---\n' "$name"
 printf 'Config: RAM=%s MB CPU=%s Disk=%s GB\n' "${RAM:-?}" "${CPU:-?}" "${DISK:-?}"
 if [ -f "$d/disk.qcow2" ]; then
  du -h "$d/disk.qcow2" 2>/dev/null
  if command -v qemu-img >/dev/null 2>&1; then qemu-img info "$d/disk.qcow2" 2>/dev/null | grep -E 'file format|virtual size|disk size' || true; fi
 else echo "Disk image: tidak ditemukan"; fi
 pidfile="$LOG_DIR/$name.pid"
 if [ -f "$pidfile" ]; then
  pid="$(cat "$pidfile" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then echo "PID record: $pid (proses hidup, guest belum terverifikasi)"; else echo "PID record: stale"; fi
 else echo "PID record: tidak ada"; fi
 if [ -f "$LOG_DIR/$name.log" ]; then echo "Log: tersedia"; else echo "Log: belum ada"; fi
done
[ "$found" -eq 1 ] || echo "Belum ada profil yang ditemukan."
echo
echo "Read-only: overview tidak mengubah atau memulai/menghentikan VM."
