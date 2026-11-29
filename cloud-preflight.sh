#!/usr/bin/env bash
# Read-only preflight checks for a Debian/Ubuntu cloud host.
set -u
echo "== AndroidVM Cloud Preflight =="
if [ -r /etc/os-release ]; then . /etc/os-release; echo "OS: ${PRETTY_NAME:-unknown}"; else echo "OS: unknown"; fi
echo "Architecture: $(uname -m)"
echo "CPU threads: $(getconf _NPROCESSORS_ONLN 2>/dev/null || echo unknown)"
if command -v free >/dev/null 2>&1; then free -h; else echo "RAM: command free tidak tersedia"; fi
if command -v df >/dev/null 2>&1; then df -h /; fi
for bin in python3 git qemu-img; do
  if command -v "$bin" >/dev/null 2>&1; then printf '%s: %s\n' "$bin" "$(command -v "$bin")"; else printf '%s: belum tersedia\n' "$bin"; fi
done
if [ -c /dev/kvm ]; then echo "/dev/kvm: tersedia"; else echo "/dev/kvm: tidak tersedia (akselerasi KVM belum terdeteksi)"; fi
echo
echo "Pemeriksaan ini hanya membaca informasi host; tidak mengubah sistem."
echo "Ketersediaan /dev/kvm saja belum menjamin guest Android dapat dijalankan.";
