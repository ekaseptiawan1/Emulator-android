#!/usr/bin/env bash
# Read-only architecture and acceleration planner. Does not launch QEMU.
set -euo pipefail

usage() {
  echo "Penggunaan: bash guest-compat-plan.sh [aarch64|x86_64]"
  echo "Contoh: bash guest-compat-plan.sh aarch64"
}
if [[ $# -gt 1 ]]; then usage; exit 2; fi

if [[ $# -eq 1 ]]; then
  GUEST_ARCH="$1"
else
  echo "Pilih arsitektur guest yang memang didukung image OS:"
  echo "1) aarch64 (ARM64)"
  echo "2) x86_64 (AMD64)"
  read -r -p "Pilihan [1/2]: " choice
  case "$choice" in
    1) GUEST_ARCH="aarch64" ;;
    2) GUEST_ARCH="x86_64" ;;
    *) echo "Pilihan tidak valid."; exit 2 ;;
  esac
fi

case "$GUEST_ARCH" in
  aarch64|arm64) GUEST_ARCH="aarch64"; QEMU_BIN="qemu-system-aarch64" ;;
  x86_64|amd64) GUEST_ARCH="x86_64"; QEMU_BIN="qemu-system-x86_64" ;;
  *) echo "Arsitektur tidak didukung oleh planner ini: $GUEST_ARCH"; usage; exit 2 ;;
esac

HOST_RAW="$(uname -m 2>/dev/null || echo unknown)"
case "$HOST_RAW" in
  aarch64|arm64) HOST_ARCH="aarch64" ;;
  x86_64|amd64) HOST_ARCH="x86_64" ;;
  *) HOST_ARCH="unknown" ;;
esac

echo "=== AndroidVM Guest Compatibility Plan (read-only) ==="
echo "Host: $HOST_RAW (normalisasi: $HOST_ARCH)"
echo "Guest yang dipilih: $GUEST_ARCH"
echo "QEMU yang dibutuhkan: $QEMU_BIN"

if command -v "$QEMU_BIN" >/dev/null 2>&1; then
  echo "[OK] Binary $QEMU_BIN tersedia: $(command -v "$QEMU_BIN")"
else
  echo "[BELUM] Binary $QEMU_BIN tidak ditemukan."
fi

if [[ -e /dev/kvm ]]; then
  if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    echo "[OK] /dev/kvm dapat diakses pengguna saat ini."
    KVM_OK=1
  else
    echo "[TERBATAS] /dev/kvm ada tetapi tidak dapat dibaca/ditulis pengguna saat ini."
    KVM_OK=0
  fi
else
  echo "[TIDAK ADA] /dev/kvm tidak tersedia."
  KVM_OK=0
fi

echo
if [[ "$HOST_ARCH" == "$GUEST_ARCH" ]]; then
  echo "Kecocokan arsitektur: host dan guest sama."
  if [[ "$KVM_OK" -eq 1 ]]; then
    echo "Rencana: QEMU dengan akselerasi KVM mungkin dapat digunakan, jika QEMU build dan VPS mengizinkannya."
  else
    echo "Rencana: QEMU TCG (emulasi software) mungkin diperlukan; performa dapat lebih rendah."
  fi
elif [[ "$HOST_ARCH" != unknown ]]; then
  echo "Kecocokan arsitektur: berbeda."
  echo "Rencana: hanya emulasi lintas arsitektur (TCG) yang mungkin; KVM host tidak mempercepat guest lintas arsitektur."
  echo "Performa bisa sangat lambat dan boot belum tentu berhasil."
else
  echo "Kecocokan arsitektur: host tidak dikenali otomatis; periksa spesifikasi VPS secara manual."
fi

echo
echo "Sebelum konfigurasi boot, pastikan:"
echo "1. Arsitektur image benar-benar $GUEST_ARCH (nama file ISO bukan bukti)."
echo "2. Image memang mendukung boot pada QEMU dan firmware/machine type yang dipilih."
echo "3. QEMU system binary tersedia dan, bila diperlukan, akses KVM disediakan admin/VPS."
echo "4. Ada image OS guest yang tepercaya serta checksum yang cocok."
echo
echo "Planner ini hanya memberi rekomendasi awal. Tidak membuat disk, mengubah konfigurasi, memasang paket, atau menjalankan guest."
