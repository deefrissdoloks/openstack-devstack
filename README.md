# Instalasi OpenStack dengan DevStack pada Ubuntu Server

Laporan praktikum instalasi **OpenStack** menggunakan **DevStack** pada Ubuntu Server 24.04 LTS (di dalam VMware),
lalu membuat dua instance dan men-deploy website statis **CyberShield** di atas **nginx**.

| | |
|---|---|
| **Nama** | Defris Doloksaribu |
| **NIM** | 43324047 |
| **Prodi** | D3 Teknologi Komputer, Institut Teknologi Del |
| **Tahun** | 2026 |

📄 **Laporan lengkap:** [PDF](docs/Laporan-Praktikum-OpenStack-DevStack.pdf) · [DOCX](docs/Laporan-Praktikum-OpenStack-DevStack.docx)
🌐 **Proyek yang di-deploy:** [cybershield-improved](https://github.com/defrisdoloksaribu/cybershield-improved)

## Gambaran Arsitektur

```mermaid
flowchart LR
    W["Windows / Browser"] -->|"HTTP · 10.157.112.64"| C
    subgraph C["VM OpenStack-Controller (DevStack) 10.157.112.64"]
        direction LR
        P["public 172.24.4.0/24"] --- R(("router-cybershield")) --- S["shared 192.168.233.0/24"]
        S --- I1["cybershield<br/>192.168.233.118<br/>FIP 172.24.4.245"]
        S --- I2["cybershield-app<br/>192.168.233.190<br/>FIP 172.24.4.188"]
    end
```

## Spesifikasi dan Komponen

| Komponen | Nilai |
|---|---|
| Virtualisasi | VMware, jaringan Bridged |
| VM Controller | 4 vCPU, RAM 8 GB, disk 60 GB |
| OS | Ubuntu Server 24.04 LTS |
| OpenStack | DevStack (dashboard Horizon) |
| Image | `ubuntu 24.04` (noble-server-cloudimg-amd64), CirrOS 0.6.3 |
| Instance 1 | `cybershield` · flavor `m1.small` (1 vCPU, 2 GB RAM, 20 GB disk) |
| Instance 2 | `cybershield-app` · flavor khusus `cs-app` (1 vCPU, 1 GB RAM, 8 GB disk) |
| Security Group | `CyberShield-SG` (SSH 22, ICMP, HTTP 80) |
| Key Pair | `cybershield-key` |

## Ringkasan Langkah

**Bagian I: Instalasi OpenStack**
1. Siapkan VM di VMware (8 GB RAM, 4 vCPU, 60 GB disk, Bridged) dan pasang Ubuntu Server 24.04 + OpenSSH.
2. Periksa jaringan, disk, dan CPU (`ip -br addr`, `ip route`, `ping`, `df -h`, `nproc`).
3. Buat user `stack` → [`scripts/01-buat-user-stack.sh`](scripts/01-buat-user-stack.sh).
4. Buat `local.conf` → [`configs/local.conf.example`](configs/local.conf.example).
5. Jalankan `./stack.sh` → [`scripts/02-install-devstack.sh`](scripts/02-install-devstack.sh).
6. Buka dashboard Horizon di `http://<IP-controller>/dashboard`.

**Bagian II: Instance pertama (`cybershield`)**
1. Periksa instances, images, flavors, dan networks.
2. Tambahkan image Ubuntu 24.04 (QCOW2, Public) dan buat key pair `cybershield-key`.
3. Buat Security Group `CyberShield-SG` (SSH, ICMP, HTTP).
4. Launch instance (image Ubuntu 24.04, flavor `m1.small`, jaringan `shared`).
5. Buat router `router-cybershield` (gateway `public`, interface `shared-subnet`) dan pasang Floating IP.
6. Akses via SSH, uji konektivitas, pasang nginx, dan uji lewat browser.

**Bagian III: Instance kedua (`cybershield-app`) dan deploy website**
1. Percobaan dengan flavor `ds1G` gagal ("No valid host was found") karena disk habis → buat flavor `cs-app` (1 vCPU, 1 GB, 8 GB).
2. Launch `cybershield-app`, pasang Floating IP, uji ping antar-instance.
3. Pasang Git dan nginx, clone proyek, salin ke `/var/www/html` → [`scripts/03-setup-webserver-instance.sh`](scripts/03-setup-webserver-instance.sh).
4. Uji website CyberShield melalui browser.

## Cuplikan Hasil

| Dashboard Horizon | Network Topology |
|---|---|
| ![Horizon](docs/images/gambar-06-horizon-overview.png) | ![Topology](docs/images/gambar-26-network-topology.png) |

| Dua instance berjalan | Website CyberShield |
|---|---|
| ![Instances](docs/images/gambar-31-instances-dua.png) | ![CyberShield](docs/images/gambar-38-cybershield-browser.png) |

Seluruh screenshot (38 gambar) ada di [`docs/images/`](docs/images/) dengan nomor yang sama seperti di laporan.

## Struktur Repository

```
.
├── README.md
├── .gitignore
├── configs/
│   └── local.conf.example
├── scripts/
│   ├── 01-buat-user-stack.sh
│   ├── 02-install-devstack.sh
│   └── 03-setup-webserver-instance.sh
└── docs/
    ├── Laporan-Praktikum-OpenStack-DevStack.pdf
    ├── Laporan-Praktikum-OpenStack-DevStack.docx
    └── images/            # gambar-01 … gambar-38
```

## Catatan Keamanan

- File private key (`*.pem`) dan `local.conf` asli **tidak** disertakan dan sudah masuk `.gitignore`.
- Password pada screenshot laporan hanya untuk lab. Jangan dipakai di lingkungan sungguhan.

## Catatan Teknis

- Aturan `iptables` dan konfigurasi `br-ex` pada node controller hilang saat VM di-restart, kecuali dibuat permanen.
