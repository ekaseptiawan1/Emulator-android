#!/data/data/com.termux/files/usr/bin/bash
set -u
MANAGER="$HOME/AndroidVM/vm-manager.sh"
CHECK="$HOME/AndroidVM/device-check.sh"
RUNNER="$HOME/AndroidVM/qemu-runner.sh"
QCHECK="$HOME/AndroidVM/qemu-check.sh"
CONTROL="$HOME/AndroidVM/vm-control.sh"
GUI="$HOME/AndroidVM/gui-launch.sh"
BACKUP="$HOME/AndroidVM/vm-backup.sh"
RUNTIME="$HOME/AndroidVM/runtime-check.sh"\nMEDIA="$HOME/AndroidVM/guest-media.sh"\nSTORAGE="$HOME/AndroidVM/vm-storage-manager.sh"
while true; do
 clear 2>/dev/null || true
 echo "================================"
 echo " ANDROID VM EXPERIMENT DASHBOARD"
 echo "================================"
 echo "1. Device compatibility check"
 echo "2. VM profile manager"
 echo "3. Experimental ISO runner"
 echo "4. QEMU and VM status"
 echo "5. VM logs / PID utility"
 echo "6. Start web GUI"
 echo "7. Project links"
 echo "8. Storage manager (read-only)"\n echo "9. Exit"
 read -r -p "Choose: " c
 case "$c" in
  1) bash "$CHECK"; read -r -p "Enter..." _ ;;
  2) bash "$MANAGER"; read -r -p "Enter..." _ ;;
  3) bash "$RUNNER"; read -r -p "Enter..." _ ;;
  4) bash "$QCHECK"; read -r -p "Enter..." _ ;;
  5) bash "$CONTROL"; read -r -p "Enter..." _ ;;
  6) bash "$GUI" ;;
  7) echo "https://github.com/ekaseptiawan1/Emulator-android"; read -r -p "Enter..." _ ;;
  8) bash "$STORAGE"; read -r -p "Enter..." _ ;;\n  9) exit 0 ;;
  *) echo "Invalid"; sleep 1 ;;
 esac
done
