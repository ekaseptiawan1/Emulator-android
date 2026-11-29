#!/data/data/com.termux/files/usr/bin/bash
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
echo "=== VM STORAGE MANAGER (READ-ONLY) ==="
echo "Lokasi: $BASE"
if [ ! -d "$BASE" ]; then echo "Folder AndroidVM belum ada."; exit 0; fi
echo
echo "Total penggunaan folder:"
du -sh "$BASE" 2>/dev/null || true
echo
echo "File disk virtual:"
find "$BASE" -type f \( -name '*.qcow2' -o -name '*.img' -o -name '*.raw' \) -print 2>/dev/null | while IFS= read -r f; do du -h "$f"; done
echo
echo "Inventaris ISO:"
if [ -d "$BASE/ISO" ]; then find "$BASE/ISO" -type f -iname '*.iso' -print 2>/dev/null | while IFS= read -r f; do du -h "$f"; done; else echo "Folder ISO belum ada."; fi
echo
echo "Folder besar:"
du -h -d 1 "$BASE" 2>/dev/null | sort -h
echo
echo "Mode read-only: script ini tidak menghapus atau mengubah file."
