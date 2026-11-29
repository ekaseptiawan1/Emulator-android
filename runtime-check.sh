#!/data/data/com.termux/files/usr/bin/bash
set -u
echo "=== VM DISPLAY RUNTIME READINESS ==="
echo "Host: $(uname -m)"; echo "Kernel: $(uname -r)"
echo
check(){ if command -v "$1" >/dev/null 2>&1; then printf '[OK] %s -> %s\n' "$1" "$(command -v "$1")"; else printf '[--] %s belum tersedia\n' "$1"; fi; }
for x in qemu-system-aarch64 qemu-system-x86_64 qemu-system-i386 qemu-system-riscv64 qemu-img python; do check "$x"; done
echo
echo "Paket QEMU (informasi pkg):"
if command -v pkg >/dev/null 2>&1; then pkg list-installed 2>/dev/null | grep -i qemu || echo "Tidak ditemukan paket QEMU yang terdeteksi."; fi
echo
echo "Display backend yang didukung binary (jika ada):"
for x in qemu-system-aarch64 qemu-system-x86_64; do
 if command -v "$x" >/dev/null 2>&1; then "$x" -display help 2>&1 | head -n 12; fi
done
echo
echo "Catatan: laporan ini hanya memeriksa kesiapan, tidak menyalakan guest OS."
echo "Di Termux, binary QEMU dan backend display sering memerlukan paket/build khusus."
