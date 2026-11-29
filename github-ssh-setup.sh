#!/usr/bin/env bash
set -Eeuo pipefail

REPO_SSH="git@github.com:ekaseptiawan1/Emulator-android.git"
KEY_DIR="${HOME}/.ssh"
KEY_FILE="${KEY_DIR}/id_ed25519_github_emulator_android"
PUB_FILE="${KEY_FILE}.pub"

say() { printf '\n%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "Git belum terpasang."
command -v ssh >/dev/null 2>&1 || die "OpenSSH belum terpasang. Pasang paket openssh terlebih dahulu."
command -v ssh-keygen >/dev/null 2>&1 || die "ssh-keygen tidak ditemukan."

if [[ ! -d "$KEY_DIR" ]]; then
  mkdir -p "$KEY_DIR"
  chmod 700 "$KEY_DIR"
fi

if [[ ! -f "$KEY_FILE" ]]; then
  say "Membuat SSH key khusus untuk repositori Emulator-android."
  say "Masukkan passphrase saat diminta agar private key terlindungi."
  ssh-keygen -t ed25519 -C "Emulator-android GitHub" -f "$KEY_FILE"
else
  say "SSH key sudah tersedia: $KEY_FILE"
fi

[[ -s "$PUB_FILE" ]] || die "Public key tidak ditemukan: $PUB_FILE"
chmod 600 "$KEY_FILE"
chmod 644 "$PUB_FILE"

say "SALIN PUBLIC KEY DI BAWAH INI KE GitHub > Settings > SSH and GPG keys > New SSH key:"
printf '\n'
cat "$PUB_FILE"
printf '\n'
say "Jangan pernah membagikan file private key: $KEY_FILE"

read -r -p "Apakah public key sudah ditambahkan ke akun GitHub? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || {
  say "Simpan public key terlebih dahulu, lalu jalankan script ini lagi."
  exit 0
}

say "Menguji autentikasi GitHub SSH..."
if ! ssh -o BatchMode=yes -o ConnectTimeout=15 -T git@github.com; then
  die "Autentikasi SSH belum berhasil. Pastikan public key sudah ditambahkan dan key yang benar digunakan. Belum ada remote yang diubah."
fi

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  die "Jalankan script dari dalam folder hasil clone repositori."
fi

git remote set-url origin "$REPO_SSH"
say "Remote origin sekarang menggunakan SSH:"
git remote -v
say "Selesai. Tes akses baca dengan: git ls-remote origin"
say "Untuk mengirim perubahan: git push"
