<div align="center">

![OpenStack DevStack](header.svg)

<br>

![Ubuntu](https://img.shields.io/badge/Ubuntu_Server-24.04_LTS-0b1422?style=flat-square&logo=ubuntu&logoColor=ff8a4c)
![OpenStack](https://img.shields.io/badge/OpenStack-DevStack-0b1422?style=flat-square&logo=openstack&logoColor=ff8a4c)
![VMware](https://img.shields.io/badge/VMware-Bridged-0b1422?style=flat-square&logoColor=3fd7ff)
![Nginx](https://img.shields.io/badge/Nginx-web_server-0b1422?style=flat-square&logo=nginx&logoColor=4cf0b2)

**Defris Doloksaribu** · NIM 43324047 · D3 Teknologi Komputer, Institut Teknologi Del · 2026

[📄 Laporan PDF](docs/Laporan-Praktikum-OpenStack-DevStack.pdf) · [📝 Laporan DOCX](docs/Laporan-Praktikum-OpenStack-DevStack.docx) · [🌐 Proyek CyberShield](https://github.com/defrisdoloksaribu/cybershield-improved) · [🔗 Portofolio](https://deefrissdoloks.github.io/defris-dolokaribu-portfolio/)

</div>

---

## 🧭 Tentang proyek

Laporan praktikum instalasi **OpenStack** menggunakan **DevStack** pada Ubuntu Server 24.04 LTS yang dijalankan di dalam VMware. Setelah OpenStack berjalan, dibuat dua instance dan website statis **CyberShield** di-deploy di atas **nginx**.

Tujuannya: memahami cara membangun cloud privat sederhana, dari instalasi sampai menjalankan layanan web di dalam instance.

## 🏗️ Gambaran arsitektur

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

## ⚙️ Spesifikasi

| Komponen | Nilai |
|---|---|
| **Virtualisasi** | VMware, jaringan Bridged |
| **VM controller** | 4 vCPU · RAM 8 GB · disk 60 GB |
| **OS** | Ubuntu Server 24.04 LTS |
| **Platform** | OpenStack via DevStack (dashboard Horizon) |
| **Image** | `ubuntu 24.04` (noble-server-cloudimg-amd64), CirrOS 0.6.3 |
| **Instance 1** | `cybershield` · flavor `m1.small` (1 vCPU · 2 GB · 20 GB) |
| **Instance 2** | `cybershield-app` · flavor `cs-app` (1 vCPU · 1 GB · 8 GB) |
| **Security group** | `CyberShield-SG` (SSH 22, ICMP, HTTP 80) |
| **Key pair** | `cybershield-key` |

## 🧩 Alur kerja

### Bagian I · Instalasi OpenStack

<details open>
<summary><b>Langkah 1–6</b></summary>

1. Siapkan VM di VMware (8 GB RAM, 4 vCPU, 60 GB disk, Bridged) lalu pasang Ubuntu Server 24.04 + OpenSSH.
2. Periksa jaringan, disk, dan CPU: `ip -br addr`, `ip route`, `ping`, `df -h`, `nproc`.
3. Buat user `stack` → [`scripts/01-buat-user-stack.sh`](scripts/01-buat-user-stack.sh)
4. Buat `local.conf` → [`configs/local.conf.example`](configs/local.conf.example)
5. Jalankan `./stack.sh` → [`scripts/02-install-devstack.sh`](scripts/02-install-devstack.sh)
6. Buka dashboard Horizon di `http://<IP-controller>/dashboard`

</details>

### Bagian II · Instance pertama (`cybershield`)

<details open>
<summary><b>Langkah 1–6</b></summary>

1. Periksa instances, images, flavors, dan networks.
2. Tambahkan image Ubuntu 24.04 (QCOW2, Public) dan buat key pair `cybershield-key`.
3. Buat security group `CyberShield-SG` (SSH, ICMP, HTTP).
4. Launch instance: image Ubuntu 24.04, flavor `m1.small`, jaringan `shared`.
5. Buat router `router-cybershield` (gateway `public`, interface `shared-subnet`) lalu pasang Floating IP.
6. Akses lewat SSH, uji konektivitas, pasang nginx, lalu uji dari browser.

</details>

### Bagian III · Instance kedua (`cybershield-app`) dan deploy website

<details open>
<summary><b>Langkah 1–4</b></summary>

1. Percobaan dengan flavor `ds1G` gagal ("No valid host was found") karena disk habis, lalu dibuat flavor `cs-app` (1 vCPU · 1 GB · 8 GB).
2. Launch `cybershield-app`, pasang Floating IP, lalu uji ping antar-instance.
3. Pasang Git dan nginx, clone proyek, salin ke `/var/www/html` → [`scripts/03-setup-webserver-instance.sh`](scripts/03-setup-webserver-instance.sh)
4. Uji website CyberShield dari browser.

</details>

## 🖼️ Cuplikan hasil

<div align="center">

| Dashboard Horizon | Network topology |
|:---:|:---:|
| ![Horizon](docs/images/gambar-06-horizon-overview.png) | ![Topology](docs/images/gambar-26-network-topology.png) |

| Dua instance berjalan | Website CyberShield |
|:---:|:---:|
| ![Instances](docs/images/gambar-31-instances-dua.png) | ![CyberShield](docs/images/gambar-38-cybershield-browser.png) |

</div>

Seluruh 38 screenshot ada di [`docs/images/`](docs/images/), dengan nomor yang sama seperti di laporan.

## 📁 Struktur repository

```
.
├── README.md
├── .gitignore
├── assets/
│   └── header.svg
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

## 🔐 Catatan keamanan

- File private key (`*.pem`) dan `local.conf` asli **tidak** disertakan. Keduanya sudah masuk `.gitignore`.
- Password yang terlihat di screenshot hanya untuk lab. Jangan dipakai di lingkungan sungguhan.

## 🛠️ Catatan teknis

- Aturan `iptables` dan konfigurasi `br-ex` di node controller hilang saat VM di-restart, kecuali dibuat permanen.

---

<div align="center">

Dibuat oleh **Defris Doloksaribu** · Masukan dan diskusi sangat diterima

</div>
