#!/data/data/com.termux/files/usr/bin/bash
# Read-only host checks; no guest boot or downloads.
set -u
echo "=== Host check ==="
echo "ABI: $(uname -m)"
echo "Kernel: $(uname -r)"
echo
if command -v free >/dev/null 2>&1; then free -h; else echo "free not installed"; fi
echo
if command -v df >/dev/null 2>&1; then df -h "$HOME"; fi
echo
echo "QEMU disk tool:"
if command -v qemu-img >/dev/null 2>&1; then qemu-img --version | head -n1; else echo "qemu-img not installed"; fi
echo
echo "Host checks only; they do not certify guest boot compatibility."
echo "A profile/disk created by this project is not a bootable Android VM by itself."
