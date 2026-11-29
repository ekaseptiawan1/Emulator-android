#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
MEDIA="$BASE/ISO"
mkdir -p "$MEDIA"
while true; do
 echo "===== GUEST MEDIA ====="
 echo "Folder: $MEDIA"
 echo "1) Daftarkan file ISO (salin ke folder ISO)"
 echo "2) Daftar file"
 echo "3) Detail file / checksum"
 echo "4) Keluar"
 read -r -p "Pilih: " opt
 case "$opt" in
  1)
   read -r -p "Path file ISO: " src
   [ -f "$src" ] || { echo "File tidak ditemukan."; continue; }
   case "$src" in *.iso|*.ISO) ;; *) echo "File harus berakhiran .iso"; continue;; esac
   name=$(basename "$src")
   [ ! -e "$MEDIA/$name" ] || { echo "File dengan nama sama sudah ada."; continue; }
   cp -- "$src" "$MEDIA/$name"
   echo "Media disalin ke $MEDIA/$name"
   ;;
  2) find "$MEDIA" -maxdepth 1 -type f -iname '*.iso' -printf '%f (%s bytes)\n' 2>/dev/null || true ;;
  3)
   find "$MEDIA" -maxdepth 1 -type f -iname '*.iso' -printf '%f\n' 2>/dev/null || true
   read -r -p "Nama file (tanpa path): " name
   [[ "$name" =~ ^[A-Za-z0-9_.-]{1,160}\.iso$ ]] || { echo "Nama tidak valid."; continue; }
   file="$MEDIA/$name"; [ -f "$file" ] || { echo "Tidak ditemukan."; continue; }
   ls -lh "$file"; sha256sum "$file"
   ;;
  4) exit 0 ;;
  *) echo "Pilihan tidak valid." ;;
 esac
done
