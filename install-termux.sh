#!/data/data/com.termux/files/usr/bin/bash
set -e
pkg update -y
pkg install git bash qemu-utils python -y
if [ ! -d "$HOME/Emulator-android" ]; then
  git clone https://github.com/ekaseptiawan1/Emulator-android.git "$HOME/Emulator-android"
else
  cd "$HOME/Emulator-android" && git pull
fi
mkdir -p "$HOME/AndroidVM"
for f in vm-manager.sh device-check.sh dashboard.sh qemu-runner.sh qemu-check.sh vm-control.sh vm-backup.sh runtime-check.sh guest-media.sh gui-server.py gui-launch.sh vm-config-editor.sh vm-storage-manager.sh vm-resource-monitor.sh vm-lifecycle-overview.sh vm-health-check.sh; do cp "$HOME/Emulator-android/$f" "$HOME/AndroidVM/$f"; done
chmod +x "$HOME/AndroidVM/"*.sh
echo "Install helper selesai. Dashboard terminal: bash ~/AndroidVM/dashboard.sh"
echo "GUI lokal: bash ~/AndroidVM/gui-launch.sh lalu buka http://127.0.0.1:8765"
