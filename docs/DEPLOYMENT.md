# VPS Deployment Guide

This guide walks you through deploying the media stack on a VPS from scratch.

## Prerequisites

- A Linux VPS (Ubuntu/Debian recommended)
- SSH access with sudo privileges
- At least 2GB RAM, 20GB storage for Docker + configs
- Additional storage for media (recommended: separate volume/disk)

---

## Table of Contents

1. [Initial Server Setup](#1-initial-server-setup)
2. [Install Docker](#2-install-docker)
3. [Clone Repository](#3-clone-repository)
4. [Configure Environment](#4-configure-environment)
5. [Deploy Stack](#5-deploy-stack)
6. [Verify Deployment](#6-verify-deployment)
7. [Next Steps](#7-next-steps)

---

## 1. Initial Server Setup

### Connect to VPS

```bash
ssh user@your-vps-ip
```

### Update System

```bash
sudo apt update && sudo apt upgrade -y
```

### Install Required Packages

```bash
sudo apt install -y git curl wget ca-certificates gnupg tree
```

### Check System Info

```bash
# Check user ID and group ID
id

# Check disk space
df -h

# Check available memory
free -h
```

**Note down your UID and GID** (usually 1000:1000) - you'll need these for the `.env` file.

---

## 2. Install Docker

### Method 1: Official Docker Installation (Recommended)

```bash
# Remove old versions (if any)
sudo apt-get remove docker docker-engine docker.io containerd runc

# Set up Docker repository
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### Method 2: Convenience Script (For Debian/Ubuntu)

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
```

### Post-Installation Setup

```bash
# Add your user to docker group (to run docker without sudo)
sudo usermod -aG docker $USER

# Apply group changes (or logout/login)
newgrp docker

# Verify Docker installation
docker --version
docker compose version

# Test Docker
docker run hello-world
```

---

## 3. Clone Repository

### Clone from GitHub/GitLab

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server
```

### Or Upload Files Manually via SCP

From your local machine:

```bash
# Upload entire directory
scp -r /path/to/media-server user@your-vps-ip:/home/user/

# Then SSH and move to proper location
ssh user@your-vps-ip
sudo mv ~/media-server /opt/media-stack
```

---

## 4. Configure Environment

### Run Setup Script

```bash
cd /opt/media-stack  # or wherever you cloned/uploaded to
chmod +x scripts/*.sh
sudo ./scripts/setup.sh
```

This script will:
- Create `/opt/media-stack` directory
- Create `/data/{downloads,media/movies,media/tv}` directories
- Set proper permissions
- Show your system's UID/GID

### Create Environment File

```bash
cd /opt/media-stack
cp .env.example .env
nano .env  # or use vi/vim
```

Update the values:

```env
# Use the UID/GID from setup script output
PUID=1000
PGID=1000

# Set your timezone
# List: https://en.wikipedia.org/wiki/List_of_tz_database_time_zones
TZ=America/New_York

# Optional: Plex claim token for remote setup
# Get from: https://www.plex.tv/claim/
# Leave empty if you'll claim via browser
PLEX_CLAIM=
```

Save and exit (`Ctrl+X`, then `Y`, then `Enter` in nano).

### Verify Directory Structure

```bash
# Check that everything is set up
tree -L 2 /opt/media-stack
tree -L 2 /data

# Check permissions
ls -la /opt/media-stack
ls -la /data
```

---

## 5. Deploy Stack

### Start Services

```bash
cd /opt/media-stack
docker compose up -d
```

### Monitor Startup

```bash
# Watch containers starting
watch docker compose ps

# Or check logs
docker compose logs -f

# Exit logs with Ctrl+C
```

Wait for all containers to show "healthy" status (may take 1-2 minutes).

### Check Container Status

```bash
docker compose ps
```

You should see all containers with "Up" status:

```
NAME         IMAGE                                  STATUS
nzbget       lscr.io/linuxserver/nzbget:latest     Up (healthy)
overseerr    lscr.io/linuxserver/overseerr:latest  Up
plex         lscr.io/linuxserver/plex:latest       Up
prowlarr     lscr.io/linuxserver/prowlarr:latest   Up (healthy)
radarr       lscr.io/linuxserver/radarr:latest     Up (healthy)
sonarr       lscr.io/linuxserver/sonarr:latest     Up (healthy)
```

---

## 6. Verify Deployment

### Run Verification Script

```bash
./scripts/verify.sh
```

This checks:
- Docker/Docker Compose installation
- Container status
- Web interface accessibility
- Volume mounts
- Port bindings

### Manual Verification

Check if ports are listening:

```bash
sudo ss -tulpn | grep -E '(9696|7878|8989|6789|5055|32400)'
```

### Configure Firewall (If Using UFW)

```bash
sudo ufw allow 9696/tcp   # Prowlarr
sudo ufw allow 7878/tcp   # Radarr
sudo ufw allow 8989/tcp   # Sonarr
sudo ufw allow 6789/tcp   # NZBGet
sudo ufw allow 5055/tcp   # Overseerr
sudo ufw allow 32400/tcp  # Plex
sudo ufw reload
```

### Access Web Interfaces

Open your browser and access (replace `YOUR_VPS_IP` with your actual server IP):

- **Prowlarr**: `http://YOUR_VPS_IP:9696`
- **Radarr**: `http://YOUR_VPS_IP:7878`
- **Sonarr**: `http://YOUR_VPS_IP:8989`
- **NZBGet**: `http://YOUR_VPS_IP:6789`
- **Overseerr**: `http://YOUR_VPS_IP:5055`
- **Plex**: `http://YOUR_VPS_IP:32400/web`

---

## 7. Next Steps

✅ Stack is deployed and running!

Now continue with:

1. **[CONFIGURATION.md](CONFIGURATION.md)** - Configure each service step-by-step
2. **[VERIFICATION.md](VERIFICATION.md)** - Test the complete workflow
3. **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Fix common issues

---

## Quick Reference Commands

```bash
# View logs
docker compose logs -f [service]

# Restart a service
docker compose restart [service]

# Restart entire stack
docker compose restart

# Stop everything
docker compose down

# Update images and restart
docker compose pull
docker compose up -d

# Check container health
docker compose ps

# Execute command in container
docker exec -it [container] bash

# View real-time resource usage
docker stats
```

---

## Management Script

For easier management, use the provided script:

```bash
# Make executable (if not already)
chmod +x scripts/manage.sh

# Show help
./scripts/manage.sh help

# Common commands
./scripts/manage.sh start
./scripts/manage.sh stop
./scripts/manage.sh restart
./scripts/manage.sh status
./scripts/manage.sh logs
./scripts/manage.sh logs radarr
./scripts/manage.sh update
./scripts/manage.sh backup
```

---

## Security Recommendations

1. **Disable Password Authentication** (Use SSH keys only)
2. **Enable Firewall** (UFW or iptables)
3. **Keep System Updated**
4. **Use Strong Passwords** for all services
5. **Consider Reverse Proxy** (Nginx/Traefik with SSL)
6. **Regular Backups** of config directory

---

## Support

If you encounter issues:
1. Check logs: `docker compose logs [service]`
2. Review [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. Verify mounts: `docker exec -it [container] ls -la /data`
4. Check permissions on `/data` directory
