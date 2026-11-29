#!/usr/bin/env bash
# Install a hardened, loopback-only systemd service for the profile dashboard.
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then
  echo "Jalankan dengan sudo: sudo bash cloud-service-install.sh"
  exit 1
fi
PROJECT_DIR="${PROJECT_DIR:-/opt/Emulator-android}"
VM_HOME="${ANDROIDVM_HOME:-/var/lib/AndroidVM}"
SERVER="$PROJECT_DIR/gui-server.py"
[ -f "$SERVER" ] || { echo "gui-server.py tidak ditemukan: $SERVER"; exit 1; }
command -v systemctl >/dev/null || { echo "systemd tidak tersedia pada host ini."; exit 1; }
id androidvm >/dev/null 2>&1 || useradd --system --home-dir "$VM_HOME" --shell /usr/sbin/nologin androidvm
install -d -o androidvm -g androidvm -m 0750 "$VM_HOME" "$VM_HOME/VMs" "$VM_HOME/ISO" "$VM_HOME/logs"
chown -R androidvm:androidvm "$VM_HOME"
AUTH_FILE="/etc/androidvm-dashboard.env"
if [ ! -s "$AUTH_FILE" ]; then
  AUTH_PASSWORD="$(/usr/bin/python3 -c 'import secrets; print(secrets.token_urlsafe(36))')"
  umask 077
  printf 'GUI_AUTH_USER=admin\nGUI_AUTH_PASSWORD=%s\n' "$AUTH_PASSWORD" > "$AUTH_FILE"
  echo "Kredensial admin baru dibuat dan disimpan di $AUTH_FILE."
else
  echo "Memakai kredensial admin yang sudah ada di $AUTH_FILE."
fi
chown root:androidvm "$AUTH_FILE"
chmod 0640 "$AUTH_FILE"
cat > /etc/systemd/system/androidvm-dashboard.service <<UNIT
[Unit]
Description=AndroidVM local profile dashboard
After=network.target

[Service]
Type=simple
User=androidvm
Group=androidvm
WorkingDirectory=$PROJECT_DIR
Environment=ANDROIDVM_HOME=$VM_HOME
Environment=GUI_HOST=127.0.0.1
Environment=GUI_PORT=8766
EnvironmentFile=/etc/androidvm-dashboard.env
ExecStart=/usr/bin/python3 $SERVER
Restart=on-failure
RestartSec=3
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
RestrictSUIDSGID=true
LockPersonality=true
MemoryDenyWriteExecute=true
ReadWritePaths=$VM_HOME
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now androidvm-dashboard.service
echo "Service aktif dengan autentikasi admin; dashboard hanya bind ke 127.0.0.1:8766."
echo "Status: sudo systemctl status androidvm-dashboard"
echo "Log: sudo journalctl -u androidvm-dashboard -n 50 --no-pager"
echo "Lihat password admin: sudo grep GUI_AUTH_PASSWORD $AUTH_FILE"
echo "Akses dari komputer melalui SSH tunnel; jangan publikasikan port 8766."
