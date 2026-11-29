# Emulator Android (Termux VM Profile Manager)

Eksperimen pengelola profil VM QEMU dengan dashboard terminal dan web GUI lokal.

## Batasan
GUI mengelola profil dan disk QCOW2 kosong saja. Tidak menjalankan guest Android, bukan emulator siap pakai. Runner ISO terpisah eksperimental, dan belum menyediakan GUI guest.

## Install
```bash
pkg update -y
pkg install git bash qemu-utils python -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash install-termux.sh
```

## Web GUI
```bash
bash ~/AndroidVM/gui-launch.sh
```
Buka browser HP ke **http://127.0.0.1:8765**. Server hanya bind ke loopback (akses lokal). Tekan Ctrl+C di Termux untuk menghentikannya.

GUI dapat membuat profil/disk, melihat inventaris, dan menghapus profil. Disk virtual kosong; OS guest belum disediakan.\n\n## Backup dan restore\n\nJalankan `bash ~/AndroidVM/vm-backup.sh` atau pilih menu Backup dari dashboard. Backup disimpan di `~/AndroidVM/backups/` sebagai arsip tar.gz. Restore tidak menimpa profil yang sudah ada.

## Terminal dashboard
```bash
bash ~/AndroidVM/dashboard.sh
```


## Display runtime readiness check\n\nMenu dashboard pilihan 8 menjalankan `runtime-check.sh` untuk mendeteksi binary QEMU dan backend display yang terdeteksi. Pemeriksaan ini tidak menjalankan guest OS.\n

## Guest ISO media manager\n\nDashboard menu 9 atau `bash ~/AndroidVM/guest-media.sh` membantu menyalin ISO ke `~/AndroidVM/ISO`, membuat inventaris, dan melihat SHA-256. Ini hanya mengelola media, bukan menjalankan guest. Pastikan ISO berasal dari sumber resmi dan perhatikan ruang penyimpanan.\n

Web GUI now also displays an ISO inventory with file sizes and SHA-256 checksums, alongside profile management. It remains a local profile/media dashboard and does not boot guest OSes.\n

## Pemantauan perangkat di GUI

Web GUI menyediakan panel status read-only untuk arsitektur perangkat, uptime, memori yang tersedia, dan ruang kosong storage pada direktori AndroidVM. Gunakan tombol Refresh status. Informasi ini diagnostik sederhana dan bukan pengukur performa guest VM.


## Monitoring log web

Web GUI menampilkan panel Monitoring log dengan pemilih profil dan membaca hingga 100 baris terakhir dari `~/AndroidVM/logs/<nama-profil>.log`. Panel ini bersifat read-only; log belum tentu ada jika runner belum membuatnya. GUI tetap hanya terikat ke `127.0.0.1`.


## Status sesi VM

Panel web Status sesi VM membaca catatan PID profil secara read-only dan mencoba memeriksa apakah PID tersebut masih ada. PID hidup tidak membuktikan guest/QEMU aktif; hasil hanya indikator proses dan catatan PID.


## Editor konfigurasi profil

Gunakan `bash ~/AndroidVM/vm-config-editor.sh` untuk mengubah RAM (512-4096 MB) dan CPU (1-4) pada konfigurasi profil. Editor menolak perubahan ketika catatan PID menunjukkan proses masih hidup. Pengubahan nilai konfigurasi tidak mengubah disk virtual.


## Storage manager (read-only)

Jalankan `bash ~/AndroidVM/vm-storage-manager.sh` atau pilih menu dashboard 8 untuk melihat total penggunaan folder, file disk virtual, inventaris ISO, dan ringkasan folder. Fitur ini tidak menghapus atau mengubah data.


## Resource monitor (snapshot)

Jalankan `bash ~/AndroidVM/vm-resource-monitor.sh` atau pilih menu dashboard 9. Menampilkan RAM host, uptime, storage, proses QEMU yang terdeteksi, dan PID records. Ini snapshot perangkat, bukan metrik guest dan bersifat read-only.


## VM Lifecycle Overview (read-only)

Jalankan `bash ~/AndroidVM/vm-lifecycle-overview.sh` atau pilih menu dashboard 10 untuk ringkasan profil, konfigurasi, metadata disk, log, dan catatan PID. Overview bersifat read-only; tidak memulai atau menghentikan proses.


## Project Health Checker (read-only)

Jalankan `bash ~/AndroidVM/vm-health-check.sh` atau pilih menu dashboard 11. Pemeriksaan memeriksa file proyek, dependensi, folder profil, key konfigurasi, rentang RAM/CPU/disk, dan disk image QEMU jika tersedia. Check tidak mengubah file.


## Cloud server (Debian/Ubuntu)

Helper `cloud-install.sh` menyiapkan dependensi dan helper proyek pada server Debian/Ubuntu berbasis apt. Jalankan setelah mengunduh/clone repositori: `sudo bash cloud-install.sh`. Script ini tidak mengatur firewall, akses publik, SSH, service web, atau menjalankan guest OS. Untuk helper dengan lokasi data default, gunakan `ANDROIDVM_HOME=/var/lib/AndroidVM` saat menjalankan script helper. Tinjau script sebelum menjalankannya pada server.


## GUI Termux dan Cloud dipisahkan

GUI Termux memakai `~/AndroidVM` dan port `8765`; jalankan `bash ~/AndroidVM/gui-launch.sh`.

GUI Cloud memakai `ANDROIDVM_HOME` (default `/var/lib/AndroidVM`) dan port `8766`; jalankan `bash /var/lib/AndroidVM/cloud-gui-launch.sh`. Bind default cloud hanya ke `127.0.0.1`, bukan IP publik. Panel hanya untuk akses lokal atau tunnel yang dikelola administrator. Script launcher cloud merujuk ke `/opt/Emulator-android/gui-server.py`. Untuk menjalankan dashboard otomatis sebagai service systemd dengan pengguna terbatas, jalankan `sudo bash /var/lib/AndroidVM/cloud-service-install.sh`, lalu periksa dengan `sudo systemctl status androidvm-dashboard`. Service tetap bind ke `127.0.0.1:8766`; akses dari luar hanya melalui SSH tunnel.


## Panduan deployment Cloud Hosting

Lihat [CLOUD-DEPLOYMENT.md](CLOUD-DEPLOYMENT.md) untuk panduan instalasi di VPS Debian/Ubuntu, pemeriksaan awal host, dan akses dashboard melalui SSH tunnel. Skrip `cloud-preflight.sh` melakukan pemeriksaan read-only OS, CPU, RAM, storage, dependensi, dan dukungan KVM.

**Keamanan:** service cloud menyediakan HTTP Basic authentication dan pemeriksaan Origin untuk permintaan perubahan, tetapi tetap hanya bind ke `127.0.0.1:8766`. Gunakan SSH tunnel; jangan mengekspos port ini atau menghubungkan domain publik secara langsung. Panduan opsi domain HTTPS dengan Nginx dan Certbot tersedia di `CLOUD-DEPLOYMENT.md` serta contoh konfigurasi `nginx/androidvm-dashboard.conf.example`. Jangan membuka port backend 8766.


Untuk mencoba akses tanpa domain, gunakan SSH Tunnel dan pemeriksaan keamanan dasar yang dijelaskan di `CLOUD-DEPLOYMENT.md`. Skrip pemeriksaan tersedia di `cloud-verify.sh` (jalankan dengan `sudo bash cloud-verify.sh`).

Untuk akses dashboard dari browser HP tanpa domain, gunakan `termux-ssh-tunnel.sh` setelah memasang OpenSSH di Termux. Lihat langkah lengkap di `CLOUD-DEPLOYMENT.md`.

Panel Status perangkat kini juga menampilkan jumlah CPU logis dan load average host (1/5/15 menit), dengan pembaruan otomatis setiap 15 detik. Load average bukan persentase penggunaan CPU dan bukan metrik guest Android.

## Panel kesiapan QEMU

Web GUI memiliki panel read-only untuk memeriksa keberadaan QEMU system emulator, `qemu-img`, akses service ke `/dev/kvm`, serta inventaris ISO dan profil. Panel ini tidak menjalankan guest dan tidak menjamin kompatibilitas Android. Lihat `CLOUD-DEPLOYMENT.md` untuk pembaruan VPS.

## Pemeriksa ISO guest

Jalankan `bash ~/AndroidVM/guest-image-check.sh nama-file.iso` untuk melihat identifikasi file, ukuran, SHA-256, arsitektur host, QEMU yang tersedia, dan akses KVM. Ini pemeriksaan read-only, bukan validasi kompatibilitas atau boot guest.

## Perencana arsitektur guest

Jalankan `bash ~/AndroidVM/guest-compat-plan.sh aarch64` atau `bash ~/AndroidVM/guest-compat-plan.sh x86_64` sesuai arsitektur image guest. Script membandingkan host/guest, QEMU, dan akses KVM tanpa menjalankan VM. Ini bukan jaminan kompatibilitas atau boot.


## Menggunakan GitHub melalui SSH

Gunakan SSH agar Git dapat mengakses repositori tanpa memasukkan token setiap kali melakukan operasi Git.

### Termux
```bash
pkg update -y
pkg install git openssh -y
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash github-ssh-setup.sh
```

Jika repositori sudah di-clone melalui HTTPS, masuk ke folder repositori lalu jalankan:
```bash
bash github-ssh-setup.sh
```

Script membuat SSH key Ed25519 khusus repositori, menampilkan public key, menguji autentikasi GitHub, lalu mengganti remote `origin` ke alamat SSH hanya jika autentikasi berhasil.

### Tambahkan public key ke GitHub
1. Salin isi public key yang ditampilkan script.
2. Buka https://github.com/settings/keys
3. Pilih **New SSH key**, beri judul perangkat, tempel public key, lalu simpan.
4. Jalankan ulang `bash github-ssh-setup.sh` dari folder repositori.

### VPS Debian/Ubuntu
```bash
sudo apt update
sudo apt install -y git openssh-client
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
bash github-ssh-setup.sh
```

**Keamanan:** private key tersimpan di perangkat dan tidak boleh dikirim ke chat, repositori, atau siapa pun. Hanya public key berakhiran `.pub` yang boleh ditambahkan ke GitHub. Jika VPS dan Termux sama-sama perlu akses GitHub, buat key terpisah pada masing-masing perangkat. Script tidak mengunggah key dan tidak mengubah remote sebelum tes SSH berhasil.
