#!/data/data/com.termux/files/usr/bin/bash
set -u
echo "=== QEMU system availability ==="
for bin in qemu-system-x86_64 qemu-system-aarch64 qemu-system-i386; do
  if command -v "$bin" >/dev/null 2>&1; then echo "[OK] $bin: $(command -v "$bin")"; "$bin" --version 2>/dev/null | head -n1; else echo "[--] $bin tidak ditemukan"; fi
done
echo
echo "=== QEMU disk utility ==="
if command -v qemu-img >/dev/null 2>&1; then qemu-img --version | head -n1; else echo "qemu-img tidak ditemukan"; fi
echo
echo "=== VM profile inventory ==="
VM_DIR="${ANDROIDVM_HOME:-$HOME/AndroidVM}/VMs"
found=0
for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] || continue; found=1; echo "- $(basename "$d")"; done
[ "$found" -eq 1 ] || echo "Belum ada profil."
echo
echo "Status check ini tidak menguji boot guest atau GUI."
