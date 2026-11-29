# Emulator Android (Termux VM Profile Manager)

Proyek eksperimen profil VM QEMU, checker, runner ISO generik, dan utilitas pemantauan lokal.

## Status dan batasan
- Profile manager membuat metadata dan disk QCOW2 kosong.
- ISO runner memerlukan QEMU system binary yang kompatibel.
- **Belum menjadi emulator Android siap pakai.** Tidak menjamin boot Android, GPU, networking, atau multi-instance.
- Emulasi x86 pada ARM host bisa lambat. Runner saat ini mode serial/terminal, bukan GUI.

## Install
```bash
pkg update -y
pkg install git bash qemu-utils -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash install-termux.sh
```

Dashboard: `bash ~/AndroidVM/dashboard.sh`

## Menu dashboard
1. Host diagnostics
2. Profile manager
3. Experimental ISO runner
4. QEMU availability/inventory
5. Log/PID utility
6. Repo
7. Exit

## Log/PID utility
Menu 5 menginventarisasi PID yang tercatat, menampilkan log runner, atau menghapus catatan PID stale. Ini bukan verifikasi guest, dan tidak melakukan kill/start otomatis.

## Runner
Runner memerlukan binary `qemu-system-x86_64` dan ISO yang kompatibel. Jangan menganggap checker sebagai bukti boot. Disk virtual kosong bukan OS; proyek ini bukan Android Emulator resmi.
