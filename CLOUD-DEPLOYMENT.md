# Panduan Cloud Hosting

Panduan ini menyiapkan **dashboard inventaris/profil** pada Debian atau Ubuntu. Proyek saat ini belum merupakan emulator Android siap pakai: profil hanya membuat metadata dan disk QCOW2 kosong; belum ada image OS guest atau GUI tampilan guest.

## 1. Persyaratan

- VPS Debian/Ubuntu berbasis apt.
- Akses administrator untuk memasang paket.
- Python 3, Git, dan qemu-utils.
- Ruang disk yang cukup untuk file disk virtual.
- Jika kelak ingin menjalankan guest QEMU, periksa dukungan virtualisasi host. Jalankan pemeriksaan awal dengan `bash cloud-preflight.sh`.

## 2. Instalasi helper

Dari VPS:

```bash
git clone https://github.com/ekaseptiawan1/Emulator-android.git
cd Emulator-android
sudo bash cloud-install.sh
```

Installer memasang dependensi dan menyalin helper ke `/var/lib/AndroidVM`. Installer tidak membuat layanan publik, tidak mengatur domain/HTTPS, dan tidak menjalankan guest.

## 3. Menjalankan dashboard secara lokal

```bash
bash /var/lib/AndroidVM/cloud-gui-launch.sh
```

Default dashboard adalah `127.0.0.1:8766`. Hentikan dengan Ctrl+C.

Untuk mengakses dari komputer pribadi, gunakan SSH port forwarding dari komputer tersebut:

```bash
ssh -L 8766:127.0.0.1:8766 USER@ALAMAT_VPS
```

Kemudian buka `http://127.0.0.1:8766` pada komputer pribadi. Ganti USER dan ALAMAT_VPS dengan detail VPS milik administrator.

## 4. Menjalankan dashboard sebagai service systemd\n\nSetelah instalasi helper, pasang service lokal yang berjalan sebagai pengguna sistem terbatas (bukan root):\n\n```bash\nsudo bash /var/lib/AndroidVM/cloud-service-install.sh\n```\n\nPeriksa service:\n\n```bash\nsudo systemctl status androidvm-dashboard\nsudo journalctl -u androidvm-dashboard -n 50 --no-pager\n```\n\nService otomatis aktif saat boot, berjalan sebagai pengguna sistem `androidvm`, dan hanya bind ke `127.0.0.1:8766`. Installer membuat kredensial HTTP Basic untuk admin. Lihat password satu kali diperlukan dengan `sudo grep GUI_AUTH_PASSWORD /etc/androidvm-dashboard.env`; simpan secara pribadi dan jangan kirimkan ke orang lain. Browser akan meminta username `admin` dan password tersebut. Untuk mengganti password, ubah file env dengan izin root lalu restart service. Untuk menghentikan atau menonaktifkannya:\n\n```bash\nsudo systemctl disable --now androidvm-dashboard\n```\n\nAkses dari komputer melalui SSH tunnel seperti pada bagian sebelumnya.\n\n## 5. Peringatan keamanan penting

**Jangan mengubah GUI_HOST menjadi 0.0.0.0 dan jangan mempublikasikan port 8766 ke internet.** GUI saat ini belum memiliki login, autentikasi, otorisasi, atau perlindungan CSRF. Endpoint pembuatan dan penghapusan profil dapat mengubah data pada server. Karena itu, dashboard hanya boleh digunakan secara lokal melalui tunnel SSH yang aksesnya dikendalikan administrator.

Jangan memasang reverse proxy publik, domain, atau HTTPS ke GUI ini sebelum lapisan autentikasi dan perlindungan request ditambahkan serta ditinjau. HTTPS saja tidak menggantikan autentikasi.

## 6. Pemeriksaan awal

```bash
bash cloud-preflight.sh
```

Skrip ini hanya membaca OS, arsitektur, CPU, RAM, storage, keberadaan tool, dan `/dev/kvm`. Hasil `/dev/kvm` yang tersedia bukan jaminan bahwa guest Android kompatibel atau dapat boot.

## Batasan saat ini

- Tidak menyediakan Android system image.
- Tidak menjamin boot Android guest.
- Tidak menyediakan streaming layar/tampilan Android melalui browser.
- Tidak menyediakan dashboard publik multi-user.
