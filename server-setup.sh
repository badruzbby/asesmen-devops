#!/usr/bin/env bash
set -euo pipefail

TZ="Asia/Jakarta"
DEBIAN_FRONTEND=noninteractive

echo "Set timezone to $TZ"
timedatectl set-timezone "$TZ"

echo "Update & upgrade"
apt update && apt upgrade -y

echo "Install basics"
apt install git curl zip python3 python3-pip -y

echo "Install Nginx"
apt install nginx -y
systemctl enable --now nginx

echo "Install MariaDB server"
apt install mariadb-server -y
systemctl enable --now mariadb

echo "Secure MariaDB"
mysql_secure_installation || true

echo "Install PHP 8.1 and extensions"
add-apt-repository -y ppa:ondrej/php
apt update
apt install php8.1-fpm php8.1-cli php8.1-mbstring php8.1-xml php8.1-mysql php8.1-zip php8.1-curl php8.1-bcmath php8.1-intl php8.1-gd -y

systemctl enable --now php8.1-fpm

echo "Install Composer (global)"
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
HASH="$(curl -sS https://composer.github.io/installer.sig)"
php composer-setup.php --version=2.2.0 --install-dir=/usr/local/bin --filename=composer -- --quiet
rm composer-setup.php
composer --version

echo "Install Node.js 16.x (NodeSource)"
curl -o- https://fnm.vercel.app/install | bash
source ~/.bashrc
fnm install 16


echo "Install Docker (convenience script)"
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh --dry-run
usermod -aG docker "${SUDO_USER:-$USER}"
rm get-docker.sh

echo "Cleanup"
apt autoremove -y
apt autoclean -y

echo "Done. Reboot recommended to apply usermod group changes."
