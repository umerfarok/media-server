# VPS Clone & Execute Guide

**Complete guide to clone this repository on your VPS and execute the media stack setup.**

This is your main reference for deployment. Follow these steps in order.

---

## 📋 What You'll Accomplish

By following this guide, you will:

1. ✅ Clone this repository to your VPS
2. ✅ Install Docker and Docker Compose
3. ✅ Set up the directory structure
4. ✅ Deploy all 6 services (Plex, Radarr, Sonarr, Prowlarr, NZBGet, Overseerr)
5. ✅ Configure each service
6. ✅ Verify the complete workflow
7. ✅ Enable remote access

**Total time**: ~30-45 minutes (excluding download time for media)

---

## 🎯 Prerequisites

Before starting, ensure you have:

- ✅ A Linux VPS (Ubuntu 20.04+ or Debian 11+ recommended)
- ✅ SSH access with sudo privileges
- ✅ At least 2GB RAM, 20GB storage
- ✅ Active Usenet provider subscription
- ✅ Indexer accounts (NZBGeek, NZBFinder, etc.)
- ✅ Plex account (free account works)
- ✅ Public IP or domain name
- ✅ Port forwarding access on router (if behind NAT)

---

## 🚀 Part 1: Initial VPS Setup

### Step 1.1: Connect to Your VPS

```bash
ssh username@your-vps-ip
```

Replace `username` and `your-vps-ip` with your actual credentials.

### Step 1.2: Update System

```bash
sudo apt update && sudo apt upgrade -y
```

### Step 1.3: Install Prerequisites

```bash
sudo apt install -y git curl wget ca-certificates gnupg lsb-release tree
```

### Step 1.4: Check Your User Info

```bash
id
```

**Important**: Note your `uid` and `gid` values. You'll need these later for the `.env` file.

Example output:
```
uid=1000(umer) gid=1000(umer) groups=1000(umer)
```

In this case: `PUID=1000` and `PGID=1000`

---

## 🐳 Part 2: Install Docker

### Step 2.1: Install Docker

**Option A: Official Method (Recommended)**

```bash
# Remove old versions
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

**Option B: Quick Install Script**

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
rm get-docker.sh
```

### Step 2.2: Configure Docker for Your User

```bash
# Add your user to docker group
sudo usermod -aG docker $USER

# Apply changes immediately
newgrp docker
```

### Step 2.3: Verify Docker Installation

```bash
docker --version
docker compose version
docker run hello-world
```

You should see successful output from all commands.

---

## 📦 Part 3: Clone Repository

### Step 3.1: Clone from Git

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server
```

**Replace** `YOUR_USERNAME/media-server` with your actual repository URL.

### Step 3.2: Verify Repository Contents

```bash
ls -la
```

You should see:
- `docker-compose.yml`
- `.env.example`
- `scripts/` directory
- Documentation files (README.md, DEPLOYMENT.md, etc.)

---

## 🛠️ Part 4: Execute Setup Scripts

### Step 4.1: Make Scripts Executable

```bash
chmod +x scripts/*.sh
```

### Step 4.2: Run Setup Script

```bash
sudo ./scripts/setup.sh
```

This script will:
- Create `/opt/media-stack/` directory
- Create `/opt/media-stack/config/` subdirectories
- Create `/data/downloads/`, `/data/media/movies/`, `/data/media/tv/`
- Set proper ownership
- Display your UID/GID

**Important**: The script will show your UID/GID. Confirm these match what you noted earlier.

### Step 4.3: Verify Directory Structure

```bash
tree -L 2 /opt/media-stack
tree -L 2 /data
```

Expected structure:

```
/opt/media-stack/
├── config/
│   ├── plex/
│   ├── overseerr/
│   ├── radarr/
│   ├── sonarr/
│   ├── prowlarr/
│   └── nzbget/

/data/
├── downloads/
└── media/
    ├── movies/
    └── tv/
```

---

## ⚙️ Part 5: Configure Environment

### Step 5.1: Copy Docker Compose and Env Files

```bash
sudo cp docker-compose.yml /opt/media-stack/
sudo cp .env.example /opt/media-stack/.env
```

### Step 5.2: Edit Environment File

```bash
cd /opt/media-stack
sudo nano .env
```

Update these values:

```env
# Use the UID/GID from 'id' command (Step 1.4)
PUID=1000
PGID=1000

# Set your timezone (https://en.wikipedia.org/wiki/List_of_tz_database_time_zones)
TZ=America/New_York

# Optional: Plex claim token (get from https://www.plex.tv/claim/)
# Leave empty if you'll claim via browser
PLEX_CLAIM=
```

**To get Plex claim token** (optional, for remote setup):
1. Visit: https://www.plex.tv/claim/
2. Sign in to your Plex account
3. Copy the claim token
4. Paste it in `.env` file
5. Note: Token expires in 4 minutes, so deploy quickly after getting it

Save and exit:
- Press `Ctrl+X`
- Press `Y`
- Press `Enter`

### Step 5.3: Verify Configuration

```bash
cat .env
```

Ensure all values are correct.

---

## 🚢 Part 6: Deploy Stack

### Step 6.1: Start Docker Compose Stack

```bash
cd /opt/media-stack
docker compose up -d
```

This will:
- Pull all Docker images (first time only, takes a few minutes)
- Create containers
- Start all services

### Step 6.2: Monitor Startup

```bash
# Watch containers starting
watch docker compose ps
```

Press `Ctrl+C` to exit watch.

Wait until all containers show "Up" or "Up (healthy)". This may take 1-2 minutes.

### Step 6.3: Check Container Status

```bash
docker compose ps
```

Expected output:

```
NAME         STATUS
nzbget       Up (healthy)
overseerr    Up
plex         Up
prowlarr     Up (healthy)
radarr       Up (healthy)
sonarr       Up (healthy)
```

If any container is not "Up", check logs:

```bash
docker compose logs [container-name]
```

---

## ✅ Part 7: Verify Deployment

### Step 7.1: Run Verification Script

```bash
cd /opt/media-stack
../media-server/scripts/verify.sh
```

Or if you moved scripts to /opt/media-stack:

```bash
./scripts/verify.sh
```

This checks:
- ✅ Docker installation
- ✅ Container status
- ✅ Web interface accessibility
- ✅ Volume mounts
- ✅ Port bindings

### Step 7.2: Verify Ports are Listening

```bash
sudo ss -tulpn | grep -E '(9696|7878|8989|6789|5055|32400)'
```

You should see all ports listening.

### Step 7.3: Configure Firewall

**If using UFW** (Ubuntu Firewall):

```bash
# Check status
sudo ufw status

# Allow required ports
sudo ufw allow 9696/tcp   # Prowlarr
sudo ufw allow 7878/tcp   # Radarr
sudo ufw allow 8989/tcp   # Sonarr
sudo ufw allow 6789/tcp   # NZBGet
sudo ufw allow 5055/tcp   # Overseerr
sudo ufw allow 32400/tcp  # Plex

# Reload firewall
sudo ufw reload
```

**If using iptables** (manual):

```bash
sudo iptables -A INPUT -p tcp --dport 9696 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 7878 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 8989 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 6789 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 5055 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 32400 -j ACCEPT
sudo iptables-save > /etc/iptables/rules.v4
```

---

## 🌐 Part 8: Access Web Interfaces

From your local computer's browser, access (replace `YOUR_VPS_IP`):

- **Prowlarr**: `http://YOUR_VPS_IP:9696`
- **Radarr**: `http://YOUR_VPS_IP:7878`
- **Sonarr**: `http://YOUR_VPS_IP:8989`
- **NZBGet**: `http://YOUR_VPS_IP:6789`
- **Overseerr**: `http://YOUR_VPS_IP:5055`
- **Plex**: `http://YOUR_VPS_IP:32400/web`

All should load successfully. ✅

---

## 🔧 Part 9: Configure Services

Now configure each service using the detailed guide:

**Follow**: [CONFIGURATION.md](CONFIGURATION.md)

**Configuration order** (important!):

1. **NZBGet** → Add Usenet provider credentials
2. **Prowlarr** → Add indexers
3. **Radarr** → Configure download client and root folder
4. **Sonarr** → Configure download client and root folder
5. **Plex** → Create libraries for movies and TV
6. **Overseerr** → Connect to Plex, Radarr, and Sonarr

**Estimated time**: 20-30 minutes

---

## 🧪 Part 10: Verify Complete Workflow

After configuration, test end-to-end:

**Follow**: [VERIFICATION.md](VERIFICATION.md)

### Quick Test:

1. **Request movie in Overseerr**
2. **Check Radarr** → Activity → Queue (should appear)
3. **Check NZBGet** → Downloads (should start downloading)
4. **Wait for completion**
5. **Check Plex** → Movies (should appear automatically)
6. **Play movie** → Should work! ✅

### Remote Access Test:

1. **From external network** (mobile data, not same WiFi):
   - Access `http://YOUR_PUBLIC_IP:32400/web`
   - Or use Plex app
2. **Should connect and stream** ✅

---

## 📊 Part 11: Management & Monitoring

### Daily Operations

```bash
# Go to stack directory
cd /opt/media-stack

# View status
docker compose ps

# View logs
docker compose logs -f

# View specific service logs
docker compose logs -f radarr

# Restart service
docker compose restart radarr

# Restart all
docker compose restart

# Stop all
docker compose down

# Start all
docker compose up -d
```

### Using Management Script

```bash
# Copy management script to stack directory
sudo cp ~/media-server/scripts/manage.sh /opt/media-stack/

# Make executable
sudo chmod +x /opt/media-stack/manage.sh

# Use it
cd /opt/media-stack
./manage.sh start      # Start stack
./manage.sh stop       # Stop stack
./manage.sh restart    # Restart stack
./manage.sh status     # Show status
./manage.sh logs       # View logs
./manage.sh update     # Update images
./manage.sh backup     # Backup configs
```

---

## 🔄 Part 12: Updates & Maintenance

### Update All Services

```bash
cd /opt/media-stack
docker compose pull
docker compose up -d
```

### Backup Configuration

```bash
cd /opt/media-stack
tar -czf ~/media-stack-backup-$(date +%Y%m%d).tar.gz \
  config/ .env docker-compose.yml
```

### Restore from Backup

```bash
cd /opt/media-stack
tar -xzf ~/media-stack-backup-*.tar.gz
docker compose up -d
```

---

## 🚨 Troubleshooting

If you encounter issues, see:

**[TROUBLESHOOTING.md](TROUBLESHOOTING.md)**

### Common Quick Fixes:

**Permission denied errors**:
```bash
sudo chown -R 1000:1000 /data
docker compose restart
```

**Container not starting**:
```bash
docker compose logs [container-name]
docker compose restart [container-name]
```

**Cannot connect between services**:
- Use container names (`nzbget`), not `localhost`
- Check they're on same network: `docker network inspect media-stack_media-network`

**Port already in use**:
```bash
sudo ss -tulpn | grep [port]
# Kill the process or change port in docker-compose.yml
```

---

## ✅ Deployment Complete!

Congratulations! Your media stack is now deployed and running.

### What You've Achieved:

✅ Fully automated media server  
✅ Request → Search → Download → Import → Stream workflow  
✅ Remote access via Plex  
✅ Clean, reproducible Docker setup  
✅ Comprehensive documentation  

### Next Steps:

1. **Add more content** - Request movies/shows in Overseerr
2. **Set up notifications** - Configure Discord/Email alerts
3. **SSL/Reverse proxy** - Add HTTPS (optional)
4. **Automated backups** - Schedule regular config backups
5. **Share with family** - Add users in Plex and Overseerr

---

## 📚 Additional Resources

- **[README.md](README.md)** - Project overview
- **[QUICKSTART.md](QUICKSTART.md)** - Condensed quick start
- **[CONFIGURATION.md](CONFIGURATION.md)** - Detailed service setup
- **[VERIFICATION.md](VERIFICATION.md)** - Testing procedures
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Problem solving
- **[CHECKLIST.md](CHECKLIST.md)** - Deployment checklist

---

## 🎯 Client Acceptance Criteria

This deployment fulfills all client requirements:

✅ **Docker-based media server rebuild from clean baseline**  
✅ **Standardized folder mappings** (`/data/downloads`, `/data/media/{movies,tv}`)  
✅ **Docker Compose setup** (reproducible)  
✅ **Clean slate** (no old configs, fresh start)  
✅ **Live end-to-end verification** (Overseerr → Plex workflow)  
✅ **Remote access** (Plex accessible externally)  
✅ **Complete documentation** (setup, configuration, troubleshooting)  
✅ **No duplicate installations** (single instance of each service)  

**Ready for final client walkthrough!** 🎉

---

## 💬 Support

For issues or questions:

1. Check logs: `docker compose logs [service]`
2. Review [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. Verify configuration in each service's web UI
4. Check [VERIFICATION.md](VERIFICATION.md) for testing procedures

---

**Happy streaming!** 🍿📺🎬
