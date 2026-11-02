#!/usr/bin/env bash
# Membuat user "stack" untuk menjalankan DevStack (Tahap 4).
# Jalankan sebagai user biasa yang punya sudo, BUKAN sebagai root.
set -e

sudo useradd -s /bin/bash -d /opt/stack -m stack
sudo chmod +x /opt/stack
echo "stack ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/stack

# Lalu pindah ke user stack:
#   sudo -u stack -i
