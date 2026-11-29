#!/data/data/com.termux/files/usr/bin/bash
# Experimental QEMU ISO launcher. Requires a compatible qemu-system binary.
set -euo pipefail
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"
command -v qemu-system-x86_64 >/dev/null 2>&1 || { echo "Binary qemu-system-x86_64 belum tersedia. Install/build QEMU system terlebih dahulu."; exit 1; }
command -v qemu-img >/dev/null 2>&1 || { echo "qemu-img tidak ditemukan."; exit 1; }
echo "Profil yang tersedia:"
for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] || continue; basename "$d"; done
read -r -p "Nama profil: " NAME
D="$VM_DIR/$NAME"
[ -f "$D/config" ] || { echo "Profil tidak ditemukan."; exit 1; }
# shellcheck disable=SC1090
source "$D/config"
read -r -p "Path ISO guest (kosong untuk batal): " ISO
[ -n "$ISO" ] && [ -f "$ISO" ] || { echo "ISO tidak ditemukan/batal."; exit 1; }
echo "Launcher ini untuk ISO guest generik; bukan jaminan image Android kompatibel."
echo "Menjalankan QEMU; performa emulasi x86 pada ARM bisa sangat lambat."
exec qemu-system-x86_64 -machine q35 -m "$RAM" -smp "$CPU" -drive "file=$D/disk.qcow2,format=qcow2" -cdrom "$ISO" -boot order=d -display none -serial mon:stdio
