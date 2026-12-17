#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="/var/www/html"

echo "[1/4] Install/start Apache2 (Ubuntu)"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y apache2
else
  echo "This script expects Ubuntu/Debian (apt-get not found)." >&2
  exit 1
fi

sudo systemctl enable apache2 >/dev/null 2>&1 || true
sudo systemctl start apache2

echo "[2/4] Clear Apache web root"
sudo rm -rf "${TARGET_DIR:?}/"* "${TARGET_DIR:?}/".[^.]* "${TARGET_DIR:?}/"..?* 2>/dev/null || true

echo "[3/4] Copy repo web files to ${TARGET_DIR}"
for f in * .*; do
  if [[ "$f" == "." || "$f" == ".." ]]; then
    continue
  fi
  if [[ "$f" == .git* || "$f" == .github* ]]; then
    continue
  fi
  if [[ "$f" == "README.md" || "$f" == "deploy-ec2-apache.sh" ]]; then
    continue
  fi
  if [[ -e "$f" ]]; then
    sudo cp -r "$f" "${TARGET_DIR}/"
  fi
done

echo "[4/4] Restart Apache"
sudo systemctl restart apache2

echo "Deployment complete."
echo "Test from EC2: curl -I http://localhost"
echo "Open from your laptop: http://<PUBLIC-IP>"

