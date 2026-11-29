#!/data/data/com.termux/files/usr/bin/bash
set -u
HOMEVM="$HOME/AndroidVM"
MANAGER="$HOMEVM/vm-manager.sh"
CHECK="$HOMEVM/device-check.sh"
RUNNER="$HOMEVM/qemu-runner.sh"
QCHECK="$HOMEVM/qemu-check.sh"
CONTROL="$HOMEVM/vm-control.sh"
GUI="$HOMEVM/gui-launch.sh"
STORAGE="$HOMEVM/vm-storage-manager.sh"
RESOURCE="$HOMEVM/vm-resource-monitor.sh"
LIFECYCLE="$HOMEVM/vm-lifecycle-overview.sh"
HEALTH="$HOMEVM/vm-health-check.sh"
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
 echo "8. Storage manager (read-only)"
 echo "9. Resource monitor (snapshot)"
 echo "10. VM lifecycle overview (read-only)"
 echo "11. Project health check (read-only)"
 echo "12. Exit"
 read -r -p "Choose: " c
 case "$c" in
  1) bash "$CHECK"; read -r -p "Enter..." _ ;;
  2) bash "$MANAGER"; read -r -p "Enter..." _ ;;
  3) bash "$RUNNER"; read -r -p "Enter..." _ ;;
  4) bash "$QCHECK"; read -r -p "Enter..." _ ;;
  5) bash "$CONTROL"; read -r -p "Enter..." _ ;;
  6) bash "$GUI" ;;
  7) echo "https://github.com/ekaseptiawan1/Emulator-android"; read -r -p "Enter..." _ ;;
  8) bash "$STORAGE"; read -r -p "Enter..." _ ;;
  9) bash "$RESOURCE"; read -r -p "Enter..." _ ;;
  10) bash "$LIFECYCLE"; read -r -p "Enter..." _ ;;
  11) bash "$HEALTH"; read -r -p "Enter..." _ ;;
  12) exit 0 ;;
  *) echo "Invalid"; sleep 1 ;;
 esac
done
