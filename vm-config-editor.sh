#!/data/data/com.termux/files/usr/bin/bash
# Simple safe profile configuration editor
set -euo pipefail
BASE="${ANDROIDVM_HOME:-$HOME/AndroidVM}"
VM_DIR="$BASE/VMs"; LOG_DIR="$BASE/logs"
mkdir -p "$LOG_DIR"
valid(){ [[ "$1" =~ ^[A-Za-z0-9_-]{1,40}$ ]]; }
echo "Profil tersedia:"
for d in "$VM_DIR"/*; do [ -d "$d" ] && [ -f "$d/config" ] && basename "$d"; done
read -r -p "Nama profil: " name
valid "$name" || { echo "Nama tidak valid"; exit 1; }
d="$VM_DIR/$name"; cfg="$d/config"
[ -f "$cfg" ] || { echo "Profil tidak ditemukan"; exit 1; }
pf="$LOG_DIR/$name.pid"
if [ -f "$pf" ]; then
 pid="$(cat "$pf")"
 if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then echo "PID tercatat hidup. Ubah konfigurasi hanya saat profil tidak berjalan."; exit 1; fi
fi
ram="$(grep '^RAM=' "$cfg" | cut -d= -f2)"; cpu="$(grep '^CPU=' "$cfg" | cut -d= -f2)"
echo "RAM sekarang: $ram MB; CPU: $cpu"
read -r -p "RAM baru (512-4096 MB): " newram
read -r -p "CPU baru (1-4): " newcpu
[[ "$newram" =~ ^[0-9]+$ && "$newcpu" =~ ^[0-9]+$ ]] || { echo "Harus angka"; exit 1; }
((newram>=512 && newram<=4096 && newcpu>=1 && newcpu<=4)) || { echo "Di luar batas"; exit 1; }
tmp="$cfg.tmp"
awk -v r="$newram" -v c="$newcpu" 'BEGIN{seenr=0;seenc=0} /^RAM=/{print "RAM="r;seenr=1;next} /^CPU=/{print "CPU="c;seenc=1;next} {print} END{if(!seenr)print "RAM="r;if(!seenc)print "CPU="c}' "$cfg" > "$tmp"
mv "$tmp" "$cfg"
echo "Konfigurasi RAM/CPU diperbarui. Disk tidak diubah."
