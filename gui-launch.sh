#!/data/data/com.termux/files/usr/bin/bash
set -e
command -v python >/dev/null 2>&1 || { echo "Python belum tersedia. Jalankan pkg install python"; exit 1; }
export ANDROIDVM_HOME="$HOME/AndroidVM"
export GUI_HOST="127.0.0.1"
export GUI_PORT="8765"
echo "GUI Termux: http://127.0.0.1:8765"
exec python "$HOME/AndroidVM/gui-server.py"
