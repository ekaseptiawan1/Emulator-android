# Emulator Android (Termux VM Profile Manager)

Eksperimen pengelola profil dan disk VM QEMU di Termux. Ini adalah alat profil, bukan runtime Android mandiri.

## Status dan batasan penting

**Prototipe profile manager saja:** membuat profil dan disk QCOW2 kosong. Proyek ini belum memasang sistem operasi guest, menyediakan tampilan virtual, atau boot Android. QEMU x86 emulation pada ARM host dapat sangat lambat dan kompatibilitas guest perlu diuji.

Untuk menjalankan OS guest pada HP Android, aplikasi VM Android yang memiliki runtime/display terintegrasi mungkin lebih sesuai. Fitur, batas VM aktif, dan pilihan image bergantung versi aplikasinya. Proyek ini tidak mengendalikan aplikasi tersebut.

## Fitur
- Profil VM dengan nama, RAM, CPU, disk.
- Daftar, inspeksi, dan penghapusan profil.
- Disk QCOW2 sparse.
- Pemeriksaan ABI, RAM, penyimpanan, dan qemu-img.
- Dashboard terminal sederhana.

## Install Termux
```bash
pkg update -y
pkg install git bash qemu-utils -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
chmod +x *.sh
bash install-termux.sh
```

## Jalankan dashboard
```bash
bash ~/AndroidVM/dashboard.sh
```

## Profile manager langsung
```bash
bash ~/AndroidVM/vm-manager.sh
```

## Host diagnostics
```bash
bash ~/AndroidVM/device-check.sh
```

## Limits
- Profil VM belum berisi OS.
- Disk QCOW2 virtual bisa tumbuh sampai ukuran virtual yang ditentukan.
- Jangan alokasikan total RAM guest melebihi RAM tersedia.
- Tidak menjamin boot Android, GPU, networking, atau simultaneous VM support.
- Ini bukan Android Emulator resmi Google.
