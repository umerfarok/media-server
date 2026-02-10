# Execution Checklist - Copy/Paste Commands

**For quick VPS deployment - copy and paste these commands in order.**

---

## 🎯 Pre-Flight

From your **local machine**, gather:

- [ ] VPS IP address: `_________________`
- [ ] SSH username: `_________________`
- [ ] Your GitHub repo URL: `_________________`
- [ ] Usenet provider credentials ready
- [ ] Indexer credentials ready
- [ ] Plex account credentials ready

---

## 📝 Part 1: Connect & Update

```bash
# Connect to VPS (replace with your details)
ssh username@your-vps-ip

# Update system
sudo apt update && sudo apt upgrade -y

# Install prerequisites
sudo apt install -y git curl wget ca-certificates gnupg lsb-release tree

# Check your UID/GID (note these down)
id
```

**Note your UID/GID here**: `PUID=_____ PGID=_____`

---

## 📝 Part 2: Install Docker

```bash
# Quick Docker install
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
rm get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER

# Apply changes
newgrp docker

# Verify
docker --version
docker compose version
docker run hello-world
```

---

## 📝 Part 3: Clone & Setup

```bash
# Clone repository (replace with your repo URL)
cd ~
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server

# Make scripts executable
chmod +x scripts/*.sh

# Run setup script
sudo ./scripts/setup.sh
```

**Note the UID/GID shown by setup script**: `_____`

---

## 📝 Part 4: Deploy

```bash
# Copy files to deployment location
sudo cp docker-compose.yml /opt/media-stack/
sudo cp .env.example /opt/media-stack/.env
sudo cp -r scripts /opt/media-stack/

# Edit environment file
cd /opt/media-stack
sudo nano .env
```

**Update these values in .env**:
```env
PUID=1000          # Your UID
PGID=1000          # Your GID
TZ=America/New_York  # Your timezone
PLEX_CLAIM=        # Optional: from https://www.plex.tv/claim/
```

Save: `Ctrl+X`, `Y`, `Enter`

```bash
# Deploy stack
docker compose up -d

# Wait ~2 minutes, then check status
docker compose ps
```

**All should show "Up" or "Up (healthy)"**

---

## 📝 Part 5: Verify

```bash
# Run verification script
./scripts/verify.sh

# Check ports
sudo ss -tulpn | grep -E '(9696|7878|8989|6789|5055|32400)'

# All should be listening
```

---

## 📝 Part 6: Configure Firewall

```bash
# If using UFW
sudo ufw allow 9696/tcp
sudo ufw allow 7878/tcp
sudo ufw allow 8989/tcp
sudo ufw allow 6789/tcp
sudo ufw allow 5055/tcp
sudo ufw allow 32400/tcp
sudo ufw reload
sudo ufw status
```

---

## 📝 Part 7: Access Services

**From your local browser**, access these URLs (replace `YOUR_VPS_IP`):

- [ ] Prowlarr: `http://YOUR_VPS_IP:9696` ✅
- [ ] Radarr: `http://YOUR_VPS_IP:7878` ✅
- [ ] Sonarr: `http://YOUR_VPS_IP:8989` ✅
- [ ] NZBGet: `http://YOUR_VPS_IP:6789` ✅
- [ ] Overseerr: `http://YOUR_VPS_IP:5055` ✅
- [ ] Plex: `http://YOUR_VPS_IP:32400/web` ✅

**All should load.**

---

## 📝 Part 8: Configure Services (Follow CONFIGURATION.md)

### NZBGet (http://YOUR_VPS_IP:6789)
- [ ] Login: `nzbget` / `tegbzn6789`
- [ ] Change password: Settings → Security → ControlPassword
- [ ] Add Usenet server: Settings → News-Servers
- [ ] Test connection
- [ ] Save all changes

### Prowlarr (http://YOUR_VPS_IP:9696)
- [ ] Set up authentication: Settings → General → Security
- [ ] Add indexers: Indexers → Add Indexer
- [ ] Add download client: Settings → Download Clients → NZBGet
  - Host: `nzbget`, Port: `6789`
- [ ] Test and save

### Radarr (http://YOUR_VPS_IP:7878)
- [ ] Set up authentication: Settings → General → Security
- [ ] Copy API Key: Settings → General → Security → API Key
  - API Key: `_______________________________`
- [ ] Add root folder: Settings → Media Management → Add Root Folder
  - Path: `/data/media/movies`
- [ ] Add download client: Settings → Download Clients → NZBGet
  - Host: `nzbget`, Port: `6789`, Category: `Movies`
- [ ] Test and save

### Sonarr (http://YOUR_VPS_IP:8989)
- [ ] Set up authentication: Settings → General → Security
- [ ] Copy API Key: Settings → General → Security → API Key
  - API Key: `_______________________________`
- [ ] Add root folder: Settings → Media Management → Add Root Folder
  - Path: `/data/media/tv`
- [ ] Add download client: Settings → Download Clients → NZBGet
  - Host: `nzbget`, Port: `6789`, Category: `TV`
- [ ] Test and save

### Back to Prowlarr
- [ ] Add Radarr app: Settings → Apps → Add Radarr
  - Radarr Server: `http://radarr:7878`
  - API Key: (from Radarr above)
  - Test and save
- [ ] Add Sonarr app: Settings → Apps → Add Sonarr
  - Sonarr Server: `http://sonarr:8989`
  - API Key: (from Sonarr above)
  - Test and save
- [ ] Sync indexers

### Plex (http://YOUR_VPS_IP:32400/web)
- [ ] Sign in with Plex account
- [ ] Claim server
- [ ] Add Movies library: `/data/media/movies`
- [ ] Add TV Shows library: `/data/media/tv`
- [ ] Enable remote access: Settings → Remote Access
- [ ] Verify shows "Fully accessible outside your network"

### Overseerr (http://YOUR_VPS_IP:5055)
- [ ] Sign in with Plex
- [ ] Connect Plex server
- [ ] Sync libraries
- [ ] Add Radarr: Settings → Services → Radarr
  - Hostname: `radarr`, Port: `7878`
  - API Key: (from Radarr above)
  - Root Folder: `/data/media/movies`
  - Test and save
- [ ] Add Sonarr: Settings → Services → Sonarr
  - Hostname: `sonarr`, Port: `8989`
  - API Key: (from Sonarr above)
  - Root Folder: `/data/media/tv`
  - Test and save

---

## 📝 Part 9: Test Complete Workflow

### Test 1: Movie Request
- [ ] Open Overseerr
- [ ] Search for a movie
- [ ] Request it
- [ ] Check Radarr → Activity → Queue (should appear within seconds)
- [ ] Check NZBGet → Downloads (should start downloading)
- [ ] Wait for download to complete
- [ ] Check `/data/media/movies/`: `ls /data/media/movies/`
- [ ] Check Plex → Movies library (should appear)
- [ ] Play movie (should work)

### Test 2: TV Show Request
- [ ] In Overseerr, request a TV episode
- [ ] Check Sonarr → Activity → Queue
- [ ] Check NZBGet → Downloads
- [ ] Wait for completion
- [ ] Check `/data/media/tv/`: `ls /data/media/tv/`
- [ ] Check Plex → TV Shows library
- [ ] Play episode

### Test 3: Remote Access
- [ ] From external network (turn off WiFi, use mobile data)
- [ ] Access `http://YOUR_PUBLIC_IP:32400/web`
- [ ] Or use Plex mobile app
- [ ] Should connect and stream

---

## 📝 Part 10: Backup & Document

```bash
# Create backup
cd /opt/media-stack
tar -czf ~/media-stack-backup-$(date +%Y%m%d).tar.gz \
  config/ .env docker-compose.yml

# List backup
ls -lh ~/media-stack-backup-*
```

**Document credentials** (store in password manager):

| Service | Username | Password | API Key |
|---------|----------|----------|---------|
| NZBGet | nzbget | _______ | N/A |
| Prowlarr | _______ | _______ | N/A |
| Radarr | _______ | _______ | _______ |
| Sonarr | _______ | _______ | _______ |
| Overseerr | (Plex) | (Plex) | N/A |
| Plex | _______ | _______ | N/A |

---

## ✅ Final Checklist

- [ ] All containers running healthy
- [ ] All services accessible
- [ ] All services configured
- [ ] All interconnections working
- [ ] Movie workflow tested end-to-end
- [ ] TV show workflow tested end-to-end
- [ ] Plex remote access working
- [ ] Credentials documented
- [ ] Configuration backed up
- [ ] Client walkthrough completed
- [ ] **CLIENT APPROVAL RECEIVED**

---

## 🎉 Deployment Complete!

Your media automation stack is now:
- ✅ Deployed
- ✅ Configured
- ✅ Verified
- ✅ Production-ready

---

## 🔄 Quick Commands for Later

```bash
# SSH to VPS
ssh username@your-vps-ip

# Go to stack
cd /opt/media-stack

# View status
docker compose ps

# View logs
docker compose logs -f [service]

# Restart service
docker compose restart [service]

# Stop all
docker compose down

# Start all
docker compose up -d

# Update all
docker compose pull && docker compose up -d

# Backup
tar -czf ~/backup-$(date +%Y%m%d).tar.gz config/ .env docker-compose.yml
```

---

## 📞 Client Walkthrough Script

**5-10 Minute Demonstration**:

1. **Show Overseerr**: 
   - "This is where you request movies and TV shows"
   - Demo: Search and request

2. **Show Radarr/Sonarr**:
   - "This is where it searches for and manages downloads"
   - Show Activity → Queue

3. **Show NZBGet**:
   - "This is the downloader"
   - Show active downloads

4. **Show Plex**:
   - "This is where you watch everything"
   - Show library, play content
   - Demo on phone (remote access)

5. **Show Management**:
   - Basic commands: start, stop, logs
   - Point to documentation

6. **Q&A**:
   - Answer questions
   - Confirm satisfaction
   - Get approval ✅

---

**Ready for client delivery!** 🚀
