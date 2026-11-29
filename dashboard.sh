#!/data/data/com.termux/files/usr/bin/bash
# Simple dashboard for local VM profiles (not a guest boot UI).
set -u
MANAGER="$HOME/AndroidVM/vm-manager.sh"
CHECK="$HOME/AndroidVM/device-check.sh"
while true; do
  clear 2>/dev/null || true
  echo "================================"
  echo " ANDROID VM PROFILE DASHBOARD"
  echo "================================"
  echo "1. Device compatibility check"
  echo "2. VM profile manager"
  echo "3. Project links"
  echo "4. Exit"
  read -r -p "Choose: " c
  case "$c" in
    1) bash "$CHECK"; read -r -p "Enter..." _ ;;
    2) bash "$MANAGER"; read -r -p "Enter..." _ ;;
    3) echo "https://github.com/ekaseptiawan1/Emulator-android"; read -r -p "Enter..." _ ;;
    4) exit 0 ;;
    *) echo "Invalid"; sleep 1 ;;
  esac
done
