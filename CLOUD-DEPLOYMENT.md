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

## Pemeriksa ISO guest (read-only)

Setelah menyalin ISO ke `/var/lib/AndroidVM/ISO`, jalankan:

```bash
sudo -u androidvm bash /var/lib/AndroidVM/guest-image-check.sh nama-file.iso
```

Di Termux, gunakan `bash ~/AndroidVM/guest-image-check.sh nama-file.iso`. Pemeriksa menampilkan identifikasi file, ukuran, SHA-256, arsitektur host, binary QEMU yang tersedia, dan akses KVM. Ia tidak memasang, mengubah, atau menjalankan ISO. Cocokkan SHA-256 dengan checksum yang diterbitkan sumber resmi sebelum mempertimbangkan media tersebut.

Pemeriksaan metadata bukan validasi kompatibilitas guest. Jangan menganggap ISO Android x86_64 dapat berjalan di host ARM dengan akselerasi; arsitektur guest, firmware, machine type, dan dukungan virtualisasi harus cocok. Fitur ini belum menambahkan boot Android.

## Perencana arsitektur guest (read-only)

Setelah helper diperbarui, pilih arsitektur yang sesuai dengan image OS guest:

```bash
# Pilih ARM64
sudo -u androidvm bash /var/lib/AndroidVM/guest-compat-plan.sh aarch64

# Atau pilih x86_64
sudo -u androidvm bash /var/lib/AndroidVM/guest-compat-plan.sh x86_64
```

Di Termux, jalankan `bash ~/AndroidVM/guest-compat-plan.sh aarch64` atau gunakan `x86_64` sesuai image. Script membandingkan arsitektur host/guest, keberadaan binary QEMU, dan akses KVM. Jika arsitektur berbeda, QEMU biasanya perlu emulasi software (TCG), yang dapat sangat lambat. Hasilnya hanya rencana awal, bukan jaminan guest dapat boot. Script tidak memasang paket, mengubah file VM, atau menjalankan guest.

## Pemeriksaan kesiapan QEMU dari dashboard

Dashboard menyediakan panel **Kesiapan QEMU** yang memeriksa secara read-only:
- binary QEMU system emulator (x86_64 atau aarch64),
- `qemu-img`,
- apakah service dapat membaca/menulis `/dev/kvm`,
- jumlah file ISO dan profil VM.

Panel ini tidak memasang QEMU, tidak mengubah izin perangkat, dan tidak menjalankan guest. Jika QEMU atau KVM belum tersedia, minta penyedia VPS memastikan dukungan virtualisasi bersarang/KVM dan paket yang sesuai. Jangan mengubah permission `/dev/kvm` secara sembarang. Walaupun semua pemeriksaan lolos, image Android dan konfigurasi guest yang cocok tetap diperlukan sebelum Android dapat boot.

Setelah mengambil pembaruan di VPS:

```bash
cd /opt/Emulator-android
sudo git pull --ff-only
sudo systemctl restart androidvm-dashboard
sudo systemctl status androidvm-dashboard
```

Buka dashboard kembali melalui SSH Tunnel, lalu tekan **Periksa kesiapan** pada panel Kesiapan QEMU.

## 6. Pemeriksaan awal

```bash
bash cloud-preflight.sh
```

Skrip ini hanya membaca OS, arsitektur, CPU, RAM, storage, keberadaan tool, dan `/dev/kvm`. Hasil `/dev/kvm` yang tersedia bukan jaminan bahwa guest Android kompatibel atau dapat boot.

## Akses tanpa domain melalui SSH Tunnel

### Akses dari browser HP Android melalui Termux

Kamu juga bisa membuat SSH Tunnel langsung dari HP Android, tanpa domain:

1. Buka Termux dan pasang OpenSSH jika belum ada:

   ```bash
   pkg update
   pkg install openssh git
   ```

2. Unduh atau perbarui repositori, lalu masuk ke foldernya:

   ```bash
   git clone https://github.com/ekaseptiawan1/Emulator-android.git
   cd Emulator-android
   ```

   Jika folder repositori sudah ada, gunakan `git pull` dari dalam folder tersebut.

3. Jalankan helper:

   ```bash
   bash termux-ssh-tunnel.sh
   ```

4. Masukkan akun dan alamat VPS saat diminta, misalnya `user@IP_VPS`. Pastikan fingerprint SSH cocok dengan fingerprint resmi VPS sebelum menerima koneksi pertama kali.
5. Biarkan Termux tetap berjalan, lalu buka browser HP ke `http://127.0.0.1:8766`. Masukkan username dan password dashboard saat diminta.
6. Untuk memutuskan koneksi, kembali ke Termux dan tekan Ctrl+C.

Jika port lokal 8766 di HP sudah digunakan, jalankan `LOCAL_PORT=8767 bash termux-ssh-tunnel.sh`, lalu buka `http://127.0.0.1:8767`.

Jangan bagikan password dashboard atau private key SSH. Helper tidak menyimpan kredensial; autentikasi SSH mengikuti konfigurasi OpenSSH di Termux.

Untuk penggunaan pribadi sebelum memiliki domain, biarkan dashboard hanya mendengarkan pada `127.0.0.1:8766`. Dari komputer yang memiliki SSH client, jalankan:

```bash
ssh -N -L 8766:127.0.0.1:8766 USER@IP_VPS
```

Ganti `USER` dan `IP_VPS` dengan akun SSH dan alamat VPS milikmu. Biarkan sesi SSH tetap berjalan, lalu buka `http://127.0.0.1:8766` pada browser komputer tersebut. Masuk dengan username dan password admin dari instalasi service.

Untuk memeriksa konfigurasi dasar di VPS:

```bash
cd /opt/Emulator-android
sudo bash cloud-verify.sh
```

Skrip memeriksa status service, alamat listener loopback, izin file kredensial, dan respons HTTP tanpa login. Skrip tidak menampilkan password dan bukan pengganti audit keamanan. Jika ada pemeriksaan gagal, jangan membuka dashboard ke internet.

Catatan: SSH Tunnel ini untuk komputer yang menjalankan perintah SSH. Untuk akses langsung dari browser HP tanpa aplikasi/klien SSH, nanti diperlukan opsi akses jarak jauh yang aman.

## 7. Opsi reverse proxy HTTPS dengan domain

Bagian ini hanya untuk administrator VPS yang sudah memiliki domain dan mengerti pengaturan DNS. Jangan aktifkan sebelum service dashboard berjalan, password admin tersimpan aman, dan kamu dapat mengelola firewall VPS.

1. Buat record DNS `A` untuk subdomain (misalnya `dashboard.example.com`) yang mengarah ke IP VPS. Jika memakai record `AAAA`, pastikan IPv6 VPS benar-benar dikonfigurasi.
2. Pasang Nginx dan Certbot:

   ```bash
   sudo apt-get update
   sudo apt-get install -y nginx certbot python3-certbot-nginx
   ```

3. Buat konfigurasi HTTP sementara di `/etc/nginx/sites-available/androidvm-dashboard` (ganti nama domain):

   ```nginx
   server {
       listen 80;
       listen [::]:80;
       server_name dashboard.example.com;
       location / { return 404; }
   }
   ```

4. Aktifkan dan periksa konfigurasi:

   ```bash
   sudo ln -s /etc/nginx/sites-available/androidvm-dashboard /etc/nginx/sites-enabled/androidvm-dashboard
   sudo nginx -t
   sudo systemctl reload nginx
   ```

5. Pastikan port 80 dapat dijangkau untuk validasi sertifikat, lalu jalankan:

   ```bash
   sudo certbot --nginx -d dashboard.example.com
   ```

6. Setelah sertifikat berhasil dibuat, gunakan contoh konfigurasi TLS dari [nginx/androidvm-dashboard.conf.example](nginx/androidvm-dashboard.conf.example). Ganti semua `dashboard.example.com` dengan domain milikmu, simpan sebagai konfigurasi site Nginx, lalu jalankan `sudo nginx -t` dan `sudo systemctl reload nginx`.

7. Firewall publik hanya perlu mengizinkan SSH dari sumber tepercaya serta HTTP/HTTPS (80/443) bila diperlukan untuk domain dan pembaruan sertifikat. **Jangan membuka port 8766**; Nginx meneruskan trafik ke service yang tetap terikat ke loopback.

Nginx template ini adalah titik awal, bukan audit keamanan menyeluruh. Gunakan password admin unik, jaga file kredensial, perbarui OS/Nginx, dan periksa pembaruan sertifikat. Jangan mengaktifkan HSTS sebelum HTTPS berfungsi dengan benar.

## Batasan saat ini

- Tidak menyediakan Android system image.
- Tidak menjamin boot Android guest.
- Tidak menyediakan streaming layar/tampilan Android melalui browser.
- Tidak menyediakan dashboard publik multi-user.

Panel Status perangkat menampilkan jumlah CPU logis serta load average host 1/5/15 menit dan memperbarui status host/sesi setiap 15 detik. Load average adalah indikator beban sistem, bukan persentase CPU dan bukan metrik performa guest VM.
