#!/data/data/com.termux/files/usr/bin/bash
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"
pass=0 warn=0 err=0
p(){ echo "[PASS] $*"; pass=$((pass+1)); }
w(){ echo "[WARN] $*"; warn=$((warn+1)); }
e(){ echo "[ERROR] $*"; err=$((err+1)); }
echo "=== PROJECT HEALTH CHECK ==="
echo "Base: $BASE"
echo
for f in vm-manager.sh device-check.sh dashboard.sh qemu-runner.sh qemu-check.sh vm-control.sh vm-backup.sh runtime-check.sh guest-media.sh gui-server.py gui-launch.sh vm-config-editor.sh vm-storage-manager.sh vm-resource-monitor.sh vm-lifecycle-overview.sh; do
 if [ -f "$BASE/$f" ]; then p "File $f"; else e "File hilang: $f"; fi
done
echo
for cmd in bash git qemu-img python; do if command -v "$cmd" >/dev/null 2>&1; then p "Dependency $cmd"; else w "Dependency tidak ditemukan: $cmd"; fi; done
echo
if [ -d "$VM_DIR" ]; then p "Folder VMs tersedia"; else w "Folder VMs belum ada"; fi
if [ -d "$VM_DIR" ]; then
 for d in "$VM_DIR"/*; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  echo "-- Profil $name --"
  if [[ "$name" =~ ^[A-Za-z0-9_-]{1,40}$ ]]; then p "Nama profil $name valid"; else e "Nama profil tidak valid: $name"; fi
  cfg="$d/config"
  if [ -f "$cfg" ]; then
   p "Config ada"
   for key in NAME RAM CPU DISK; do value="$(grep -m1 "^$key=" "$cfg" | cut -d= -f2- | tr -d '"' | tr -d "'" || true)"; [ -n "$value" ] || e "$name: key $key kosong/tidak ada"; done
   ram="$(grep -m1 '^RAM=' "$cfg" | cut -d= -f2- | tr -d '"' | tr -d "'" || true)"
   cpu="$(grep -m1 '^CPU=' "$cfg" | cut -d= -f2- | tr -d '"' | tr -d "'" || true)"
   disk="$(grep -m1 '^DISK=' "$cfg" | cut -d= -f2- | tr -d '"' | tr -d "'" || true)"
   [[ "$ram" =~ ^[0-9]+$ ]] && ((ram>=512 && ram<=4096)) || e "$name: RAM di luar rentang/invalid"
   [[ "$cpu" =~ ^[0-9]+$ ]] && ((cpu>=1 && cpu<=4)) || e "$name: CPU invalid"
   [[ "$disk" =~ ^[0-9]+$ ]] && ((disk>=4 && disk<=64)) || e "$name: DISK invalid"
  else e "$name: config hilang"; fi
  if [ -f "$d/disk.qcow2" ]; then p "$name: disk image tersedia"; if command -v qemu-img >/dev/null 2>&1; then if qemu-img info "$d/disk.qcow2" >/dev/null 2>&1; then p "$name: disk metadata dapat dibaca"; else e "$name: qemu-img gagal membaca disk"; fi; fi; else w "$name: disk image tidak ada"; fi
 done
fi
echo
if [ -d "$BASE" ]; then df -h "$BASE" 2>/dev/null || w "df tidak tersedia"; fi
echo
printf 'Ringkasan: PASS=%d WARN=%d ERROR=%d\n' "$pass" "$warn" "$err"
echo "Check ini diagnostik; tidak mengubah atau memperbaiki file."
