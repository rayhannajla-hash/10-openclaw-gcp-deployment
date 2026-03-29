# ☁️ OpenClaw Self-hosted AI Gateway — GCP Deployment

> Panduan lengkap deploy OpenClaw di Google Cloud Platform menggunakan Docker.  
> Dokumentasi perjalanan dari trial-error multi-platform hingga berhasil di GCP.

![Status](https://img.shields.io/badge/VM%20%2B%20Docker-✅%20Running-brightgreen)
![Platform](https://img.shields.io/badge/platform-Google%20Cloud%20Platform-4285F4)
![Method](https://img.shields.io/badge/deployment-Docker-2496ED)

---

## 🗺️ Perjalanan Multi-Platform

Sebelum berhasil di GCP, sudah dicoba berbagai platform:

| Platform | Status | Kendala |
|----------|--------|---------|
| Railway | ❌ Gagal | Masalah payment / tier |
| Render | ❌ Gagal | Kompatibilitas build |
| Koyeb | ❌ Gagal | Kompatibilitas |
| Oracle Cloud | ❌ Gagal | Network/firewall kompleks |
| **GCP (e2-micro)** | ✅ **Berhasil** | VM + Docker berjalan |

**Lesson learned:** GCP free tier (e2-micro VM) paling stabil untuk self-hosting OpenClaw dengan kontrol penuh atas network dan firewall.

---

## ✨ Status Saat Ini

- ✅ GCP VM setup & running
- ✅ Docker installed & configured
- ✅ OpenClaw container deployed
- ✅ AINUN Telegram Bot terhubung (via deployment lokal)
- 🔧 Browser extension connection — sedang troubleshooting

---

## 🏗️ Arsitektur Deployment

```
┌──────────────────────────────────────────────┐
│           Google Cloud Platform               │
│                                               │
│  ┌─────────────────────────────────────────┐  │
│  │         GCP VM (e2-micro)                │  │
│  │         Ubuntu 22.04 LTS                 │  │
│  │                                           │  │
│  │  ┌─────────────────────────────────────┐ │  │
│  │  │       Docker Container               │ │  │
│  │  │       OpenClaw Gateway               │ │  │
│  │  │       Port: 3000                     │ │  │
│  │  └─────────────────────────────────────┘ │  │
│  │                                           │  │
│  │  Firewall: allow TCP 3000 (custom)        │  │
│  └─────────────────────────────────────────┘  │
│                                               │
│  External IP: [your-gcp-external-ip]          │
└──────────────────────────────────────────────┘
         ↑                        ↑
   Browser Extension          Telegram Bot
   (troubleshooting)          (✅ connected)
```

---

## ⚙️ Setup GCP VM

### Step 1 — Buat VM Instance

```bash
# Via GCP Console:
# Compute Engine → VM Instances → Create Instance
# Name: openclaw-vm
# Region: asia-southeast1 (Singapore) — dekat Indonesia
# Machine type: e2-micro (free tier eligible)
# OS: Ubuntu 22.04 LTS
# Boot disk: 10GB
# Firewall: Allow HTTP + HTTPS
```

### Step 2 — Tambah Firewall Rule untuk Port 3000

```bash
# GCP Console: VPC Network → Firewall → Create Firewall Rule
# Name: allow-openclaw
# Direction: Ingress
# Target: All instances
# Source IP: 0.0.0.0/0
# Protocol: TCP
# Port: 3000
```

### Step 3 — Connect ke VM & Install Docker

```bash
# SSH ke VM via GCP Console (klik "SSH" di VM list)
# Atau via terminal:
gcloud compute ssh openclaw-vm --zone=asia-southeast1-a

# Install Docker
sudo apt update
sudo apt install -y docker.io docker-compose
sudo systemctl enable docker
sudo systemctl start docker

# Tambah user ke group docker (agar tidak perlu sudo)
sudo usermod -aG docker $USER
newgrp docker

# Verifikasi
docker --version
docker run hello-world
```

### Step 4 — Deploy OpenClaw

```bash
# Pull dan jalankan OpenClaw
docker pull [openclaw-image]
docker run -d \
  --name openclaw \
  --restart unless-stopped \
  -p 3000:3000 \
  -v openclaw-data:/app/data \
  [openclaw-image]

# Cek status
docker ps
docker logs openclaw
```

### Step 5 — Verifikasi

```bash
# Test dari dalam VM
curl http://localhost:3000/health

# Test dari luar (ganti dengan External IP VM kamu)
curl http://YOUR_GCP_EXTERNAL_IP:3000/health
```

---

## 🔧 Troubleshooting

### OpenClaw tidak bisa diakses dari luar VM

```bash
# Cek container berjalan
docker ps

# Cek logs
docker logs openclaw --tail 50

# Cek firewall GCP sudah dibuat
# GCP Console → VPC Network → Firewall Rules
# Harus ada rule untuk port 3000

# Test koneksi dari VM
curl localhost:3000
```

### Docker container terus restart

```bash
docker logs openclaw --tail 100
# Baca pesan error, sesuaikan konfigurasi
```

### VM kehabisan disk

```bash
df -h
# Bersihkan docker image yang tidak terpakai
docker system prune -f
```

### Browser Extension tidak connect (🔧 In Progress)

Kemungkinan penyebab yang sedang diperiksa:
- CORS policy di OpenClaw
- HTTPS requirement dari browser extension (HTTP tidak diterima)
- URL format yang salah di extension settings
- Firewall blocking specific request type

Workaround sementara: gunakan via Telegram Bot (AINUN) yang sudah berjalan.

---

## 💰 Estimasi Biaya GCP

| Resource | Tier | Biaya |
|----------|------|-------|
| e2-micro VM | Free tier (750 jam/bulan) | $0 |
| 10GB Boot Disk | Free tier (30GB/bulan) | $0 |
| Network egress | < 1GB/bulan | $0 |
| **Total** | | **~$0/bulan** |

> ⚠️ Free tier berlaku untuk 1 e2-micro VM per akun. Cek syarat terbaru di GCP pricing page.

---

## 📁 Struktur Repo

```
10-openclaw-gcp-deployment/
├── README.md
├── docs/
│   ├── gcp-setup.md           # Panduan GCP setup detail
│   └── troubleshooting.md     # Solusi masalah yang pernah dialami
├── scripts/
│   ├── install-docker.sh      # Script install Docker di Ubuntu
│   └── deploy-openclaw.sh     # Script deploy OpenClaw container
└── docker/
    └── docker-compose.yml     # Docker Compose untuk deployment mudah
```

---

## 🔗 Referensi

- [GCP Free Tier](https://cloud.google.com/free)
- [Docker Documentation](https://docs.docker.com)
- [GCP Firewall Rules](https://cloud.google.com/vpc/docs/firewalls)
- [OpenClaw GitHub](https://github.com/openclaw)

---

*Part of [Budhi's AI Engineer Portfolio](https://github.com/budhi/ai-portfolio)*
