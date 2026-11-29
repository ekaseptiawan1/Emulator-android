# Emulator Android (Termux VM Profile Manager)

Proyek eksperimental untuk membuat profil VM QEMU dan mencoba boot ISO guest generik melalui QEMU system.

## Status dan batasan
- Profile manager membuat metadata dan disk QCOW2 kosong.
- Runner mencoba boot ISO guest generik jika binary `qemu-system-x86_64` tersedia.
- **Ini belum menjadi emulator Android siap pakai.** Tidak menjamin image Android-x86/Android boot, akselerasi GPU, networking, atau multi-instance.
- Emulasi x86 pada perangkat ARM biasanya berat/lambat. Jangan gunakan alokasi RAM besar yang dapat membuat perangkat tidak stabil.

## Install di Termux
```bash
pkg update -y
pkg install git bash qemu-utils -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash install-termux.sh
```

## Dashboard
```bash
bash ~/AndroidVM/dashboard.sh
```

## Menu
- Pemeriksaan host
- Profile manager (membuat/list/inspect/delete profil)
- Runner ISO eksperimen (runner membutuhkan QEMU system binary)

## Runner ISO
Pilih menu runner, profil, lalu path file ISO yang sudah dimiliki/diunduh dari sumber resmi. Runner menggunakan tampilan terminal/serial (`-display none`); ISO GUI kemungkinan tidak menampilkan desktop grafis lewat konfigurasi ini.

## Diagnostics
```bash
bash ~/AndroidVM/device-check.sh
```

## Keterbatasan
Disk virtual bukan OS; ISO dan kompatibilitas guest menjadi tanggung jawab eksperimen. Ini bukan Android Emulator resmi Google.
