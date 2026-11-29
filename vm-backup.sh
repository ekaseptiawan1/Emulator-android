#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
BASE="$HOME/AndroidVM"
VM_DIR="$BASE/VMs"
BACKUPS="$BASE/backups"
mkdir -p "$BACKUPS"
valid(){ [[ "$1" =~ ^[A-Za-z0-9_-]{1,40}$ ]]; }
while true; do
 echo "===== VM BACKUP ====="
 echo "1) Backup profil"
 echo "2) Restore backup"
 echo "3) Daftar backup"
 echo "4) Keluar"
 read -r -p "Pilih: " opt
 case "$opt" in
  1)
   if [ ! -d "$VM_DIR" ]; then echo "Folder profil belum ada."; continue; fi
   echo "Profil tersedia:"
   for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] && echo "- $(basename "$d")"; done
   read -r -p "Nama profil: " name; valid "$name" || { echo "Nama tidak valid."; continue; }
   src="$VM_DIR/$name"; [ -f "$src/config" ] || { echo "Profil tidak ditemukan."; continue; }
   stamp=$(date +%Y%m%d-%H%M%S); archive="$BACKUPS/$name-$stamp.tar.gz"
   tar -czf "$archive" -C "$VM_DIR" "$name"
   echo "Backup tersimpan: $archive"
   ;;
  2)
   echo "Backup:"
   ls -1 "$BACKUPS"/*.tar.gz 2>/dev/null || { echo "Belum ada backup."; continue; }
   read -r -p "Nama file backup (tanpa path): " file
   [[ "$file" =~ ^[A-Za-z0-9_-]{1,40}-[0-9]{8}-[0-9]{6}\.tar\.gz$ ]] || { echo "Nama file tidak valid."; continue; }
   archive="$BACKUPS/$file"; [ -f "$archive" ] || { echo "File tidak ditemukan."; continue; }
   tmp="$BASE/.restore-tmp"; rm -rf "$tmp"; mkdir -p "$tmp"
   tar -tzf "$archive" | grep -Eq '^([A-Za-z0-9_-]{1,40}/)(config|disk\.qcow2)$' || { echo "Struktur backup tidak dikenal."; rm -rf "$tmp"; continue; }
   tar -xzf "$archive" -C "$tmp"
   restored=$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -n1)
   name=$(basename "$restored"); valid "$name" || { echo "Nama profil tidak valid."; rm -rf "$tmp"; continue; }
   [ -f "$restored/config" ] || { echo "Config tidak ada."; rm -rf "$tmp"; continue; }
   [ ! -e "$VM_DIR/$name" ] || { echo "Profil dengan nama tersebut sudah ada. Tidak ditimpa."; rm -rf "$tmp"; continue; }
   mkdir -p "$VM_DIR"; mv "$restored" "$VM_DIR/$name"; rm -rf "$tmp"
   echo "Restore berhasil: $name"
   ;;
  3) ls -lh "$BACKUPS"/*.tar.gz 2>/dev/null || echo "Belum ada backup." ;;
  4) exit 0 ;;
  *) echo "Pilihan tidak valid." ;;
 esac
done
