#!/data/data/com.termux/files/usr/bin/bash
set -e
pkg update -y
pkg install git bash qemu-utils -y
cd "$HOME"
if [ -d Emulator-android ]; then echo "Repo folder exists. Update using cd ~/Emulator-android && git pull"; else git clone https://github.com/ekaseptiawan1/Emulator-android.git; fi
cd "$HOME/Emulator-android"
chmod +x vm-manager.sh
echo "Run: ~/Emulator-android/vm-manager.sh"
