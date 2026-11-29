# Emulator Android (Termux VM Profile Manager)

Proyek eksperimental untuk membuat profil VM QEMU dan mencoba boot ISO guest generik.

## Status dan batasan
- Profile manager membuat metadata dan disk QCOW2 kosong.
- ISO runner hanya berfungsi jika QEMU system binary yang kompatibel tersedia.
- **Belum menjadi emulator Android siap pakai.** Tidak menjamin image Android boot, GPU, networking, atau multi-instance.
- Emulasi x86 pada ARM host biasanya berat. Gunakan konfigurasi konservatif.

## Instalasi
```bash
pkg update -y
pkg install git bash qemu-utils -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash install-termux.sh
```

Dashboard:
```bash
bash ~/AndroidVM/dashboard.sh
```

## Menu dashboard
1. Pemeriksaan host
2. Profile manager
3. Runner ISO eksperimental
4. Pemeriksaan binary QEMU dan inventaris profil
5. Tautan repo
6. Keluar

## Pemeriksaan QEMU
Menu 4 memeriksa binary QEMU system yang dikenal dan profil lokal. Pemeriksaan ini tidak menguji boot guest.

## ISO runner
Runner mengharuskan binary `qemu-system-x86_64` dan ISO yang sesuai. Konfigurasi sekarang menggunakan mode serial tanpa GUI; OS grafis mungkin tidak terlihat. ISO harus diperoleh dari sumber tepercaya dan kompatibilitas tidak dijamin.

## Batasan
Disk virtual kosong bukan OS. Proyek ini bukan Android Emulator resmi Google dan belum menyediakan multi-instance runtime.
