#!/usr/bin/env bash
# Instala la Touch Bar en MacBookPro13,2 (chip T1) con Ubuntu/Xubuntu y kernel 7.x
set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
COMMIT="$(cat "$REPO_DIR/UPSTREAM_COMMIT")"
sudo apt install -y git dkms build-essential "linux-headers-$(uname -r)"
WORK="$(mktemp -d)"
git clone https://github.com/F13-Kr1pt0n/macbook-pro-touchbar-driver.git "$WORK/drv"
cd "$WORK/drv"
git checkout "$COMMIT"
patch -p1 < "$REPO_DIR/kernel7-fix.patch"
if sudo dkms status -m appleibridge -v 0.1 | grep -q appleibridge; then
  sudo dkms remove appleibridge/0.1 --all
fi
sudo rm -rf /usr/src/appleibridge-0.1
sudo mkdir -p /usr/src/appleibridge-0.1
sudo cp -r . /usr/src/appleibridge-0.1
sudo dkms add -m appleibridge -v 0.1
sudo dkms build -m appleibridge -v 0.1
sudo dkms install -m appleibridge -v 0.1
sudo cp "$REPO_DIR/touchbar.conf" /etc/modprobe.d/touchbar.conf
sudo cp "$REPO_DIR/touchbar.service" /etc/systemd/system/touchbar.service
sudo systemctl daemon-reload
sudo systemctl enable touchbar.service
echo "Listo. Reinicia el computador para activar la Touch Bar."
