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
cp "$HOME/Emulator-android/vm-manager.sh" "$HOME/AndroidVM/vm-manager.sh"
cp "$HOME/Emulator-android/device-check.sh" "$HOME/AndroidVM/device-check.sh"
cp "$HOME/Emulator-android/dashboard.sh" "$HOME/AndroidVM/dashboard.sh"
chmod +x "$HOME/AndroidVM/"*.sh
echo "Install helper selesai. Jalankan: bash ~/AndroidVM/dashboard.sh"
