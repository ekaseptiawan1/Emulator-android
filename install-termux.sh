#!/data/data/com.termux/files/usr/bin/bash
set -e
pkg update -y
pkg install git bash qemu-utils -y
if [ ! -d "$HOME/Emulator-android" ]; then
  git clone https://github.com/ekaseptiawan1/Emulator-android.git "$HOME/Emulator-android"
else
  cd "$HOME/Emulator-android" && git pull
fi
mkdir -p "$HOME/AndroidVM"
for f in vm-manager.sh device-check.sh dashboard.sh qemu-runner.sh qemu-check.sh vm-control.sh; do cp "$HOME/Emulator-android/$f" "$HOME/AndroidVM/$f"; done
chmod +x "$HOME/AndroidVM/"*.sh
echo "Install helper selesai. Jalankan: bash ~/AndroidVM/dashboard.sh"
echo "Kontrol tambahan hanya mengamati PID/log; belum melakukan start/stop guest."
