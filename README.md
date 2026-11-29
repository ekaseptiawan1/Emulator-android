# Emulator Android (Termux VM Manager)

Eksperimen pengelola konfigurasi VM QEMU di Termux/Android ARM64.

> **Status: prototipe konfigurasi.** Belum menyediakan guest Android bootable, GUI, atau runtime Android. Membuat instance hanya membuat metadata dan disk QCOW2 kosong. QEMU x86 emulation tidak cocok untuk sebagian besar HP ARM; guest image dan boot flow harus diuji terpisah.

## Fitur
- Buat konfigurasi VM (nama, RAM, CPU, disk).
- Daftar, inspect, hapus konfigurasi.
- Disk QCOW2 sparse/dynamic.
- Validasi input.

## Instalasi
```sh
pkg update
pkg install qemu-utils bash git
 git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
chmod +x vm-manager.sh
./vm-manager.sh
```

## Batasan
- VM belum memiliki OS.
- Belum ada menu Start/boot guest.
- Disk QCOW2 tumbuh dinamis hingga ukuran virtual yang ditentukan.
- Jangan alokasikan RAM total melebihi RAM tersedia.
- Ini bukan Android Emulator resmi Google.

Instance disimpan lokal di `~/AndroidVM/VMs/<nama>`, di luar repositori.
