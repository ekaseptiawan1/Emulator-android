#!/usr/bin/env bash
# Read-only inspection of an ISO image; never mounts or boots it.
set -euo pipefail
BASE="${ANDROIDVM_HOME:-${HOME}/AndroidVM}"
ISO_DIR="$BASE/ISO"

echo "=== AndroidVM Guest Image Inspector (read-only) ==="
if [[ ! -d "$ISO_DIR" ]]; then echo "Folder ISO belum tersedia: $ISO_DIR"; exit 1; fi
if [[ $# -gt 1 ]]; then
  echo "Penggunaan: bash guest-image-check.sh [nama-file.iso]"
  exit 2
fi

if [[ $# -eq 1 ]]; then
  NAME="$1"
else
  echo "ISO yang tersedia:"
  found=0
  for candidate in "$ISO_DIR"/*.iso "$ISO_DIR"/*.ISO; do
    [[ -f "$candidate" ]] || continue
    printf ' - %s\n' "$(basename "$candidate")"
    found=1
  done
  [[ "$found" -eq 1 ]] || echo "Belum ada file ISO."
  read -r -p "Nama file ISO (tanpa path): " NAME
fi

if [[ ! "$NAME" =~ ^[A-Za-z0-9_.-]{1,160}\.iso$ ]]; then
  echo "Nama file tidak valid. Gunakan nama file .iso sederhana."
  exit 2
fi
ISO="$ISO_DIR/$NAME"
if [[ ! -f "$ISO" ]]; then
  echo "File tidak ditemukan: $ISO"
  exit 1
fi

echo
printf 'File: %s\n' "$NAME"
if command -v du >/dev/null 2>&1; then du -h "$ISO"; fi
if command -v file >/dev/null 2>&1; then
  printf 'Identifikasi: '
  file -b "$ISO" || true
else
  echo "Identifikasi: perintah file belum tersedia"
fi
if command -v sha256sum >/dev/null 2>&1; then
  printf 'SHA-256: '
  sha256sum "$ISO" | awk '{print $1}'
elif command -v shasum >/dev/null 2>&1; then
  printf 'SHA-256: '
  shasum -a 256 "$ISO" | awk '{print $1}'
else
  echo "SHA-256: utilitas checksum belum tersedia"
fi

echo
echo "Host: $(uname -m 2>/dev/null || echo unknown)"
for bin in qemu-system-aarch64 qemu-system-x86_64 qemu-system-riscv64; do
  if command -v "$bin" >/dev/null 2>&1; then
    printf '[TERSEDIA] %s\n' "$bin"
  else
    printf '[TIDAK ADA] %s\n' "$bin"
  fi
done
if [[ -e /dev/kvm ]]; then
  if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    echo "[TERSEDIA] /dev/kvm dapat dibaca dan ditulis oleh pengguna saat ini"
  else
    echo "[TERSEDIA TERBATAS] /dev/kvm ada tetapi tidak dapat diakses oleh pengguna saat ini"
  fi
else
  echo "[TIDAK ADA] /dev/kvm"
fi

echo
echo "Catatan penting:"
echo "- Pemeriksaan ini hanya membaca file dan informasi host; ISO tidak dijalankan."
echo "- Identifikasi file dan arsitektur host tidak membuktikan ISO kompatibel dengan QEMU."
echo "- Pastikan checksum cocok dengan nilai yang diterbitkan sumber resmi."
echo "- Jangan boot ISO yang tidak dikenal atau tidak tepercaya."
