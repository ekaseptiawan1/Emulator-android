#!/data/data/com.termux/files/usr/bin/bash
# Experimental Termux QEMU VM configuration manager.
# Creates metadata and empty QCOW2 disks only; does not boot Android.
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"
mkdir -p "$VM_DIR"
pause(){ read -r -p "Enter untuk kembali..." _; }
list_vms(){ local found=0 d; echo "=== VM ==="; for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] || continue; source "$d/config"; found=1; printf "%s | RAM %s MB | CPU %s | Disk %s GB\n" "$NAME" "$RAM" "$CPU" "$DISK"; done; [ "$found" -eq 0 ] && echo "Belum ada VM."; }
create_vm(){ local NAME RAM CPU DISK D; read -r -p "Nama VM: " NAME; [[ "$NAME" =~ ^[a-zA-Z0-9_-]{1,40}$ ]] || { echo "Nama invalid."; return; }; D="$VM_DIR/$NAME"; [ -e "$D" ] && { echo "Nama sudah ada."; return; }; read -r -p "RAM MB (512-4096): " RAM; read -r -p "CPU (1-4): " CPU; read -r -p "Disk GB (4-64): " DISK; [[ "$RAM" =~ ^[0-9]+$ && "$CPU" =~ ^[0-9]+$ && "$DISK" =~ ^[0-9]+$ ]] || { echo "Input harus angka."; return; }; (( RAM>=512 && RAM<=4096 && CPU>=1 && CPU<=4 && DISK>=4 && DISK<=64 )) || { echo "Nilai di luar batas."; return; }; command -v qemu-img >/dev/null 2>&1 || { echo "Install qemu-utils."; return; }; mkdir -p "$D" || return; if ! qemu-img create -f qcow2 "$D/disk.qcow2" "${DISK}G"; then rmdir "$D" 2>/dev/null || true; echo "Gagal membuat disk."; return; fi; printf 'NAME=%q\nRAM=%q\nCPU=%q\nDISK=%q\n' "$NAME" "$RAM" "$CPU" "$DISK" > "$D/config"; echo "Konfigurasi dan disk kosong berhasil dibuat: $NAME"; echo "Belum ada OS Android yang dapat boot."; }
inspect_vm(){ local NAME D; read -r -p "Nama VM: " NAME; D="$VM_DIR/$NAME"; [ -f "$D/config" ] || { echo "Tidak ditemukan."; return; }; source "$D/config"; printf "Nama: %s\nRAM: %s MB\nCPU: %s\nDisk: %s GB\n" "$NAME" "$RAM" "$CPU" "$DISK"; [ -f "$D/disk.qcow2" ] && qemu-img info "$D/disk.qcow2"; }
delete_vm(){ local NAME D CONFIRM; read -r -p "Nama VM: " NAME; D="$VM_DIR/$NAME"; [ -d "$D" ] || { echo "Tidak ditemukan."; return; }; read -r -p "Ketik HAPUS: " CONFIRM; [ "$CONFIRM" = HAPUS ] || { echo "Dibatalkan."; return; }; rm -rf -- "$D"; echo "Dihapus."; }
while true; do echo; echo "===== Android VM Manager (prototype) ====="; echo "1. Buat konfigurasi VM"; echo "2. Daftar VM"; echo "3. Periksa VM"; echo "4. Hapus VM"; echo "5. Keluar"; read -r -p "Pilihan: " choice; case "$choice" in 1) create_vm; pause;; 2) list_vms; pause;; 3) inspect_vm; pause;; 4) delete_vm; pause;; 5) exit 0;; *) echo "Pilihan salah."; pause;; esac; done
