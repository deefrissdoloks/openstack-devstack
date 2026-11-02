#!/usr/bin/env bash
# Instalasi DevStack (Tahap 5-6). Jalankan sebagai user "stack".
set -e

git clone https://opendev.org/openstack/devstack
cd devstack

# Buat local.conf (isi mengikuti configs/local.conf.example), ganti password-nya:
nano local.conf

./stack.sh
