#!/usr/bin/env bash
# Menyiapkan web server CyberShield di instance cybershield-app (Langkah 26-28).
# Jalankan DI DALAM instance (user ubuntu).
set -e

sudo apt update
sudo apt install -y git nginx

git clone --depth 1 https://github.com/defrisdoloksaribu/cybershield-improved.git
cd cybershield-improved

sudo cp -r ./* /var/www/html/
curl -I http://localhost     # harapannya: HTTP/1.1 200 OK
