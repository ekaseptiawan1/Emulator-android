#!/data/data/com.termux/files/usr/bin/bash
# Experimental local process control helpers for QEMU profiles.
set -u
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"
LOG_DIR="$BASE/logs"
mkdir -p "$LOG_DIR"
pause(){ read -r -p "Enter untuk kembali..." _; }
valid(){ [[ "$1" =~ ^[a-zA-Z0-9_-]{1,40}$ ]]; }
list(){ echo "=== Profil dan status PID ==="; local d name pid; for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] || continue; name=$(basename "$d"); pidfile="$LOG_DIR/$name.pid"; if [ -f "$pidfile" ]; then pid=$(cat "$pidfile"); if kill -0 "$pid" 2>/dev/null; then echo "$name : PID $pid (proses hidup; belum diverifikasi sebagai guest aktif)"; else echo "$name : PID stale"; fi; else echo "$name : belum tercatat berjalan"; fi; done; }
logs(){ read -r -p "Nama profil: " name; valid "$name" || { echo "Nama tidak valid"; return; }; f="$LOG_DIR/$name.log"; [ -f "$f" ] || { echo "Log belum ada"; return; }; tail -n 60 "$f"; }
clean_pid(){ read -r -p "Nama profil: " name; valid "$name" || { echo "Nama tidak valid"; return; }; p="$LOG_DIR/$name.pid"; [ -f "$p" ] || { echo "PID belum tercatat"; return; }; pid=$(cat "$p"); if kill -0 "$pid" 2>/dev/null; then echo "PID masih hidup. Tidak menghapus catatan."; else rm -f "$p"; echo "Catatan PID stale dihapus."; fi; }
while true; do echo; echo "=== VM CONTROL / OBSERVABILITY ==="; echo "1. Inventaris status PID"; echo "2. Lihat log"; echo "3. Bersihkan catatan PID stale"; echo "4. Keluar"; read -r -p "Pilihan: " c; case "$c" in 1) list; pause;; 2) logs; pause;; 3) clean_pid; pause;; 4) exit 0;; *) echo "Pilihan salah"; pause;; esac; done
