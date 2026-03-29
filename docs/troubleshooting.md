# 🔧 Troubleshooting — OpenClaw GCP Deployment

Dokumentasi masalah nyata yang pernah dialami beserta solusinya.

---

## Platform Journey

### Mengapa GCP?

Sudah dicoba beberapa platform sebelum GCP:

**Railway** → Masalah payment verification untuk free tier  
**Render** → Build pipeline gagal untuk image OpenClaw  
**Koyeb** → Kompatibilitas container  
**Oracle Cloud Always Free** → Berhasil buat VM tapi network/firewall terlalu kompleks untuk setup awal  
**GCP e2-micro** → ✅ Paling stabil, kontrol penuh, free tier jelas

---

## Masalah & Solusi

### 1. VM tidak bisa SSH setelah dibuat

**Gejala:** Tombol SSH di GCP Console timeout  
**Solusi:**
- Tunggu 2-3 menit setelah VM created (boot time)
- Cek VM Status = "Running" di Console
- Pastikan firewall allow SSH (port 22) — biasanya sudah default

### 2. Docker permission denied

**Gejala:** `permission denied while trying to connect to the Docker daemon`  
**Solusi:**
```bash
sudo usermod -aG docker $USER
newgrp docker
# Atau logout dan login ulang ke SSH
```

### 3. Port 3000 tidak bisa diakses dari luar

**Gejala:** `curl http://EXTERNAL_IP:3000` timeout dari laptop  
**Solusi:** Buat Firewall Rule di GCP:
```
VPC Network → Firewall → Create Rule
Name: allow-openclaw-3000
Direction: Ingress
Targets: All instances in the network
Source IPv4 ranges: 0.0.0.0/0
Protocols and ports: TCP 3000
```

### 4. Container langsung stop setelah docker run

**Gejala:** `docker ps` tidak menampilkan container OpenClaw  
**Solusi:**
```bash
# Cek exit code dan error
docker logs openclaw

# Kemungkinan: konfigurasi kurang / environment variable belum diset
# Cek docker-compose.yml dan sesuaikan environment
```

### 5. VM disk penuh

**Gejala:** Container gagal start, log error "no space left"  
**Solusi:**
```bash
df -h                          # Cek penggunaan disk
docker system prune -f         # Hapus image/container tidak terpakai
docker volume prune -f         # Hapus volume tidak terpakai
```

### 6. Browser Extension tidak connect (Status: In Progress)

**Gejala:** Extension tidak bisa terhubung ke `http://EXTERNAL_IP:3000`  
**Yang sudah dicoba:**
- Cek URL format di extension settings
- Cek CORS headers di OpenClaw response
- Test via curl (berhasil) vs browser (gagal)

**Dugaan penyebab:**
- Browser modern memblokir mixed content (HTTPS page → HTTP endpoint)
- Perlu setup HTTPS dengan SSL certificate (Let's Encrypt)
- Solusi yang akan dicoba: setup nginx reverse proxy + certbot

**Workaround sementara:** Akses via Telegram Bot (AINUN) yang sudah berjalan normal.

---

## Perintah Berguna

```bash
# Cek status semua container
docker ps -a

# Restart container
docker restart openclaw

# Lihat log real-time
docker logs -f openclaw

# Masuk ke dalam container
docker exec -it openclaw sh

# Cek resource usage VM
htop
df -h
free -h

# Update container ke versi terbaru
docker pull [openclaw-image]
docker compose down
docker compose up -d
```

---

## Checklist Setup

- [ ] GCP VM created (e2-micro, Ubuntu 22.04)
- [ ] Docker installed & user added to docker group
- [ ] Firewall rule untuk port 3000 dibuat
- [ ] OpenClaw container running
- [ ] Health check endpoint responds: `curl localhost:3000/health`
- [ ] Accessible from external: `curl http://EXTERNAL_IP:3000/health`
- [ ] Telegram Bot (AINUN) connected ✅
- [ ] Browser extension connected 🔧
