#!/data/data/com.termux/files/usr/bin/bash
set -e
command -v python >/dev/null 2>&1 || { echo "Python belum tersedia. Jalankan pkg install python"; exit 1; }
cd "$HOME/AndroidVM"
echo "GUI akan tersedia di http://127.0.0.1:8765"
python "$HOME/AndroidVM/gui-server.py"
