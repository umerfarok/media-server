# Quick Start Guide for VPS Deployment

This is a condensed guide for deploying the media stack on a fresh VPS. For detailed information, see [DEPLOYMENT.md](DEPLOYMENT.md).

---

## ⚡ TL;DR - 5 Minute Setup

```bash
# 1. Connect to VPS
ssh user@your-vps-ip

# 2. Update system and install Docker
sudo apt update && sudo apt upgrade -y
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
newgrp docker

# 3. Clone repository
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server

# 4. Run setup script
chmod +x scripts/*.sh
sudo ./scripts/setup.sh

# 5. Configure environment
cd /opt/media-stack
cp .env.example .env
nano .env  # Update PUID, PGID, TZ

# 6. Deploy
docker compose up -d

# 7. Verify
./scripts/verify.sh

# 8. Access services
# Open browser: http://YOUR_VPS_IP:5055 (Overseerr)
```

---

## 📝 Step-by-Step Walkthrough

### Step 1: Initial VPS Setup (2 minutes)

```bash
# SSH into your VPS
ssh user@your-vps-ip

# Update system
sudo apt update && sudo apt upgrade -y

# Install git and utilities
sudo apt install -y git curl wget ca-certificates gnupg tree

# Check your UID/GID (note this down)
id
```

---

### Step 2: Install Docker (2 minutes)

```bash
# Download and run Docker install script
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add your user to docker group
sudo usermod -aG docker $USER

# Apply group changes
newgrp docker

# Verify installation
docker --version
docker compose version

# Test Docker
docker run hello-world
```

---

### Step 3: Clone Repository (30 seconds)

**Option A: From GitHub/GitLab**

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server
```

**Option B: Upload via SCP** (from your local machine)

```bash
# From local machine
scp -r /path/to/media-server user@your-vps-ip:/home/user/

# Then SSH into VPS
ssh user@your-vps-ip
```

---

### Step 4: Run Setup Script (1 minute)

```bash
cd ~/media-server
chmod +x scripts/*.sh
sudo ./scripts/setup.sh
```

This creates:
- `/opt/media-stack/` directory
- `/data/downloads/`, `/data/media/movies/`, `/data/media/tv/`
- Proper permissions

**Note the UID/GID** shown in the output!

---

### Step 5: Configure Environment (1 minute)

```bash
cd /opt/media-stack
cp .env.example .env
nano .env
```

Update these values:

```env
PUID=1000          # Your UID from step 4
PGID=1000          # Your GID from step 4
TZ=America/New_York  # Your timezone
PLEX_CLAIM=        # Optional: Get from https://www.plex.tv/claim/
```

Press `Ctrl+X`, then `Y`, then `Enter` to save.

---

### Step 6: Deploy Stack (2 minutes)

```bash
cd /opt/media-stack
docker compose up -d
```

Wait for containers to start (watch with):

```bash
watch docker compose ps
```

All containers should show "Up" or "Up (healthy)".

---

### Step 7: Verify Deployment (1 minute)

```bash
cd /opt/media-stack
./scripts/verify.sh
```

This checks:
- Container status ✅
- Web interfaces ✅
- Volume mounts ✅
- Port bindings ✅

---

### Step 8: Configure Firewall (1 minute)

If using UFW:

```bash
sudo ufw allow 9696/tcp   # Prowlarr
sudo ufw allow 7878/tcp   # Radarr
sudo ufw allow 8989/tcp   # Sonarr
sudo ufw allow 6789/tcp   # NZBGet
sudo ufw allow 5055/tcp   # Overseerr
sudo ufw allow 32400/tcp  # Plex
sudo ufw reload
```

---

### Step 9: Access Services

Open browser and access (replace `YOUR_VPS_IP`):

- **Overseerr**: `http://YOUR_VPS_IP:5055`
- **Plex**: `http://YOUR_VPS_IP:32400/web`
- **Radarr**: `http://YOUR_VPS_IP:7878`
- **Sonarr**: `http://YOUR_VPS_IP:8989`
- **Prowlarr**: `http://YOUR_VPS_IP:9696`
- **NZBGet**: `http://YOUR_VPS_IP:6789`

---

## 🎯 Next: Configure Services

Now that stack is deployed, configure each service:

Follow **[CONFIGURATION.md](CONFIGURATION.md)** in this order:

1. **NZBGet** - Add Usenet provider
2. **Prowlarr** - Add indexers
3. **Radarr** - Configure download client and root folder
4. **Sonarr** - Configure download client and root folder
5. **Plex** - Add libraries and enable remote access
6. **Overseerr** - Connect to Plex, Radarr, Sonarr

---

## ✅ Post-Configuration Checklist

After configuration, verify:

- [ ] NZBGet can connect to Usenet provider
- [ ] Prowlarr has working indexers
- [ ] Radarr connected to Prowlarr and NZBGet
- [ ] Sonarr connected to Prowlarr and NZBGet
- [ ] Plex libraries created (`/data/media/movies`, `/data/media/tv`)
- [ ] Plex remote access enabled
- [ ] Overseerr connected to Plex, Radarr, Sonarr

---

## 🧪 Test Complete Workflow

1. Open Overseerr
2. Request a movie
3. Check Radarr → Activity → Queue
4. Check NZBGet → Downloads
5. Wait for completion
6. Check Plex → Movies library
7. Play the movie ✅

**Success!** 🎉

---

## 🚨 Common Issues

| Issue | Quick Fix |
|-------|-----------|
| "Permission denied" | `sudo chown -R 1000:1000 /data` |
| "Cannot connect" | Use container names (`nzbget`, not `localhost`) |
| Port already in use | `sudo ss -tulpn \| grep [port]` |
| Plex remote access fails | Check router port forwarding |

Full troubleshooting: **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)**

---

## 🔄 Daily Management

```bash
# Start/stop stack
./scripts/manage.sh start
./scripts/manage.sh stop

# View logs
./scripts/manage.sh logs
./scripts/manage.sh logs radarr

# Update images
./scripts/manage.sh update

# Backup configs
./scripts/manage.sh backup
```

---

## 🎬 What You've Built

A fully automated media stack:

```
User requests in Overseerr
         ↓
Radarr/Sonarr searches via Prowlarr
         ↓
NZBGet downloads from Usenet
         ↓
Radarr/Sonarr imports to media folder
         ↓
Plex serves to all your devices
```

**Enjoy your automated media server!** 🍿

---

## 📚 Full Documentation

- **[README.md](README.md)** - Project overview
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Detailed VPS deployment
- **[CONFIGURATION.md](CONFIGURATION.md)** - Service configuration
- **[VERIFICATION.md](VERIFICATION.md)** - Testing workflow
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Fix issues

---

## 💡 Pro Tips

1. **Always use container names** in connections (`nzbget`, not `localhost`)
2. **Keep `/data` mappings consistent** across all services
3. **Enable authentication** on all services
4. **Backup configs regularly**: `./scripts/manage.sh backup`
5. **Monitor logs** when troubleshooting: `docker compose logs -f`
6. **Update regularly**: `./scripts/manage.sh update`

---

## 🎯 Acceptance Criteria

This deployment meets all client requirements:

✅ **Clean baseline** - Fresh Docker setup  
✅ **Docker Compose** - Reproducible stack  
✅ **Standardized folders** - `/data/downloads`, `/data/media/{movies,tv}`  
✅ **No duplicates** - Single instance of each service  
✅ **Complete workflow** - Overseerr → Radarr/Sonarr → NZBGet → Plex  
✅ **Remote access** - Plex accessible externally  
✅ **Documentation** - Comprehensive guides provided  

**Ready for live verification call!** 📞
