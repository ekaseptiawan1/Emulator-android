#!/usr/bin/env bash
# Bootstrap project utilities on Debian/Ubuntu cloud hosts.
# This sets up tools and local project files only; it does not boot guest OSes.
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then
  echo "Jalankan script ini dengan sudo, misalnya: sudo bash cloud-install.sh"
  exit 1
fi
if ! command -v apt-get >/dev/null 2>&1; then
  echo "Installer ini mendukung distro Debian/Ubuntu berbasis apt."
  exit 1
fi
PROJECT_DIR="${PROJECT_DIR:-/opt/Emulator-android}"
VM_HOME="${ANDROIDVM_HOME:-/var/lib/AndroidVM}"
apt-get update
apt-get install -y git bash qemu-utils python3 file
if [ ! -d "$PROJECT_DIR/.git" ]; then
  git clone https://github.com/ekaseptiawan1/Emulator-android.git "$PROJECT_DIR"
else
  git -C "$PROJECT_DIR" pull --ff-only
fi
mkdir -p "$VM_HOME"
for f in vm-manager.sh device-check.sh dashboard.sh qemu-runner.sh qemu-check.sh vm-control.sh vm-backup.sh runtime-check.sh guest-media.sh vm-config-editor.sh vm-storage-manager.sh vm-resource-monitor.sh vm-lifecycle-overview.sh vm-health-check.sh guest-image-check.sh guest-compat-plan.sh gui-server.py cloud-gui-launch.sh cloud-preflight.sh cloud-service-install.sh; do
  if [ -f "$PROJECT_DIR/$f" ]; then install -m 0755 "$PROJECT_DIR/$f" "$VM_HOME/$f"; fi
done
echo "Cloud setup helper selesai."
echo "Project: $PROJECT_DIR"
echo "Data helper: $VM_HOME"
echo "Untuk menggunakan helper, tetapkan ANDROIDVM_HOME=$VM_HOME"
echo "Catatan: ini bukan Android guest runtime atau web server publik."
