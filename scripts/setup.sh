#!/usr/bin/env bash
set -euo pipefail
trap 'echo "Setup failed at line $LINENO" >&2' ERR
[ "$EUID" -eq 0 ] || { echo "Run with sudo"; exit 1; }
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_DIR"
apt-get update && apt-get install -y nginx python3 curl ufw openssl openssh-server dnsutils
id webapp &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin webapp
install -d -o root -g webapp -m 750 /opt/webapp /opt/webapp/app /opt/webapp/config
install -d -o webapp -g webapp -m 750 /opt/webapp/logs
install -o root -g webapp -m 640 app/app.py /opt/webapp/app/app.py
[ -f /opt/webapp/config/app.env ] || install -o root -g webapp -m 640 config/app.env.example /opt/webapp/config/app.env
install -m 644 config/webapp.service /etc/systemd/system/webapp.service
systemctl daemon-reload && systemctl enable --now webapp && systemctl restart webapp
if [ ! -f /etc/ssl/certs/webapp.crt ] || [ ! -f /etc/ssl/private/webapp.key ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 -subj "/CN=webapp" -keyout /etc/ssl/private/webapp.key -out /etc/ssl/certs/webapp.crt
fi
install -m 644 config/nginx-webapp.conf /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl enable --now nginx && systemctl restart nginx
TARGET_USER="${SUDO_USER:-root}"
KEYS="$(getent passwd "$TARGET_USER" | cut -d: -f6)/.ssh/authorized_keys"
if [ -s "$KEYS" ]; then
  printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-hardening.conf
  sshd -t && mkdir -p /run/sshd && (service ssh restart || systemctl restart ssh)
else
  echo "No SSH key found: password login left ON"
fi
ufw default deny incoming && ufw default allow outgoing
ufw allow 22/tcp && ufw allow 80/tcp && ufw allow 443/tcp && ufw --force enable
curl -fsS --retry 5 --retry-connrefused --retry-delay 1 http://127.0.0.1/health
echo && echo "Setup complete"
