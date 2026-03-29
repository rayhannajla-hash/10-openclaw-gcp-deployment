#!/bin/bash
# install-docker.sh
# Script install Docker di Ubuntu 22.04 (GCP VM)
# Jalankan: bash install-docker.sh

set -e

echo "========================================"
echo " Install Docker — Ubuntu 22.04"
echo "========================================"

# Update package list
echo "[1/5] Update package list..."
sudo apt update -y

# Install Docker
echo "[2/5] Install Docker..."
sudo apt install -y docker.io docker-compose

# Enable & start Docker service
echo "[3/5] Enable Docker service..."
sudo systemctl enable docker
sudo systemctl start docker

# Add current user to docker group
echo "[4/5] Add $USER to docker group..."
sudo usermod -aG docker $USER

# Verify
echo "[5/5] Verifikasi instalasi..."
docker --version
docker compose version

echo ""
echo "========================================"
echo " Docker berhasil diinstall!"
echo " PENTING: Logout dan login ulang agar"
echo " perubahan group docker berlaku."
echo " Atau jalankan: newgrp docker"
echo "========================================"
