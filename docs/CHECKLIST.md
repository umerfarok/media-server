# Deployment Checklist

Use this checklist to ensure complete and correct deployment.

---

## Pre-Deployment

- [ ] VPS provisioned with Ubuntu/Debian
- [ ] SSH access configured
- [ ] Usenet provider account active
- [ ] Indexer accounts active (NZBGeek, etc.)
- [ ] Plex account created
- [ ] Domain/IP documented
- [ ] Firewall access confirmed

---

## Phase 1: Infrastructure Setup

- [ ] SSH connected to VPS
- [ ] System updated: `sudo apt update && sudo apt upgrade -y`
- [ ] Git installed
- [ ] Docker installed and running
- [ ] Docker Compose available (v2)
- [ ] User added to docker group
- [ ] Docker tested: `docker run hello-world`
- [ ] UID/GID documented (run `id`)

---

## Phase 2: Repository Setup

- [ ] Repository cloned to VPS
- [ ] Scripts made executable: `chmod +x scripts/*.sh`
- [ ] Setup script executed: `sudo ./scripts/setup.sh`
- [ ] `/opt/media-stack/` directory created
- [ ] `/data/downloads/` created
- [ ] `/data/media/movies/` created
- [ ] `/data/media/tv/` created
- [ ] Permissions set correctly

---

## Phase 3: Configuration

- [ ] `.env` file created from `.env.example`
- [ ] PUID updated in `.env`
- [ ] PGID updated in `.env`
- [ ] Timezone updated in `.env`
- [ ] PLEX_CLAIM obtained (optional)
- [ ] `docker-compose.yml` reviewed
- [ ] No syntax errors in config files

---

## Phase 4: Deployment

- [ ] Stack deployed: `docker compose up -d`
- [ ] All containers started
- [ ] All containers show "healthy" status
- [ ] No error messages in logs
- [ ] Verification script passed: `./scripts/verify.sh`
- [ ] All ports listening
- [ ] Firewall rules configured

---

## Phase 5: Service Configuration

### NZBGet
- [ ] Web UI accessible
- [ ] Default password changed
- [ ] Usenet provider configured
- [ ] Connection tested successfully
- [ ] Download path verified: `/downloads`

### Prowlarr
- [ ] Web UI accessible
- [ ] Authentication configured
- [ ] Indexers added
- [ ] Indexers tested (green checkmarks)
- [ ] Download client (NZBGet) added
- [ ] Download client tested

### Radarr
- [ ] Web UI accessible
- [ ] Authentication configured
- [ ] API key documented
- [ ] Root folder added: `/data/media/movies`
- [ ] Download client (NZBGet) configured
- [ ] Download client tested
- [ ] Prowlarr app added with API key
- [ ] Indexers synced from Prowlarr
- [ ] Test search successful

### Sonarr
- [ ] Web UI accessible
- [ ] Authentication configured
- [ ] API key documented
- [ ] Root folder added: `/data/media/tv`
- [ ] Download client (NZBGet) configured
- [ ] Download client tested
- [ ] Prowlarr app added with API key
- [ ] Indexers synced from Prowlarr
- [ ] Test search successful

### Plex
- [ ] Web UI accessible
- [ ] Server claimed
- [ ] Movies library created: `/data/media/movies`
- [ ] TV Shows library created: `/data/media/tv`
- [ ] Remote access enabled
- [ ] Shows "Fully accessible outside your network"
- [ ] Port 32400 forwarded on router

### Overseerr
- [ ] Web UI accessible
- [ ] Signed in with Plex account
- [ ] Plex server connected
- [ ] Libraries synced
- [ ] Radarr server added
- [ ] Radarr connection tested
- [ ] Sonarr server added
- [ ] Sonarr connection tested
- [ ] Notifications configured (optional)

---

## Phase 6: Verification

### Container Health
- [ ] `docker compose ps` shows all "Up (healthy)"
- [ ] No containers restarting
- [ ] Resource usage normal: `docker stats`

### Volume Mounts
- [ ] Radarr sees `/data`: `docker exec radarr ls /data`
- [ ] Sonarr sees `/data`: `docker exec sonarr ls /data`
- [ ] NZBGet sees `/downloads`: `docker exec nzbget ls /downloads`
- [ ] Plex sees `/data/media`: `docker exec plex ls /data/media`
- [ ] Permissions correct on all mounts

### Connectivity
- [ ] Radarr → NZBGet: `docker exec radarr wget -qO- http://nzbget:6789`
- [ ] Sonarr → NZBGet: `docker exec sonarr wget -qO- http://nzbget:6789`
- [ ] Overseerr → Radarr: Working in UI
- [ ] Overseerr → Sonarr: Working in UI
- [ ] Overseerr → Plex: Working in UI

### End-to-End Workflow Test - Movie
- [ ] Movie requested in Overseerr
- [ ] Request appears in Radarr queue
- [ ] Prowlarr shows search queries
- [ ] NZBGet starts downloading
- [ ] Download completes
- [ ] Radarr imports to `/data/media/movies/`
- [ ] File visible: `ls /data/media/movies/`
- [ ] Plex scans and shows movie
- [ ] Movie plays in Plex

### End-to-End Workflow Test - TV Show
- [ ] TV episode requested in Overseerr
- [ ] Request appears in Sonarr queue
- [ ] Prowlarr shows search queries
- [ ] NZBGet starts downloading
- [ ] Download completes
- [ ] Sonarr imports to `/data/media/tv/`
- [ ] File visible: `ls /data/media/tv/`
- [ ] Plex scans and shows episode
- [ ] Episode plays in Plex

### Remote Access
- [ ] Plex remote settings show "Fully accessible"
- [ ] Tested from external network (mobile data)
- [ ] Can access `http://PUBLIC_IP:32400/web`
- [ ] Can browse library remotely
- [ ] Can stream content remotely

---

## Phase 7: Documentation

- [ ] Server IP/hostname documented
- [ ] All passwords stored in password manager
- [ ] Radarr API key saved
- [ ] Sonarr API key saved
- [ ] Prowlarr credentials saved
- [ ] NZBGet credentials saved
- [ ] Backup created: `./scripts/manage.sh backup`
- [ ] Backup location documented

---

## Phase 8: Handoff

### Deliverables Checklist
- [ ] Docker Compose file provided
- [ ] `.env.example` provided
- [ ] All documentation provided:
  - [ ] README.md
  - [ ] DEPLOYMENT.md
  - [ ] CONFIGURATION.md
  - [ ] VERIFICATION.md
  - [ ] TROUBLESHOOTING.md
  - [ ] QUICKSTART.md
  - [ ] CHECKLIST.md (this file)
- [ ] Scripts provided:
  - [ ] setup.sh
  - [ ] verify.sh
  - [ ] manage.sh
- [ ] `.gitignore` configured
- [ ] Repository pushed to Git

### Client Confirmation
- [ ] Live demonstration completed
- [ ] Request → Download → Import → Plex workflow verified
- [ ] Remote access verified from external network
- [ ] 5-10 min walkthrough conducted
- [ ] Client can access all services
- [ ] Client understands basic management:
  - [ ] How to restart services
  - [ ] How to view logs
  - [ ] How to make requests
  - [ ] How to monitor downloads
- [ ] Client confirms acceptance criteria met
- [ ] Client confirms satisfaction

---

## Acceptance Criteria (From Client Requirements)

✅ **Complete only after live verification:**

### Must-Have Features
- [x] Clean Docker rebuild (no duplicates)
- [x] Docker Compose setup (reproducible)
- [x] Standard folder structure:
  - [x] `/data/downloads`
  - [x] `/data/media/movies`
  - [x] `/data/media/tv`
- [x] Consistent volume mappings
- [x] All containers use identical `/data` mappings

### Live Verification
- [ ] Overseerr request triggers download
- [ ] Radarr/Sonarr imports successfully
- [ ] Plex automatically shows media
- [ ] Remote streaming works externally
- [ ] **Client confirms** all above working

### Deliverables
- [x] Docker Compose file
- [x] Folder/mount documentation
- [x] Clean environment (no duplicates)
- [ ] Walkthrough completed (5-10 minutes)

---

## Post-Deployment

- [ ] Automated backups scheduled (optional)
- [ ] Monitoring set up (optional)
- [ ] SSL/reverse proxy configured (optional)
- [ ] Client onboarding materials provided
- [ ] Support channels established
- [ ] Follow-up scheduled (if needed)

---

## Notes Section

Document any deviations, special configurations, or client-specific requirements:

```
Date: _________________
Server IP: _________________
Special notes:




Issues encountered and resolved:




```

---

## Sign-Off

**Deployed by**: ______________________  
**Date**: ______________________  
**Client approval**: ______________________  
**Date**: ______________________  

---

## Quick Reference for Client

```bash
# View status
docker compose ps

# View logs
./scripts/manage.sh logs

# Restart service
docker compose restart [service]

# Stop all
./scripts/manage.sh stop

# Start all
./scripts/manage.sh start

# Backup
./scripts/manage.sh backup

# Update
./scripts/manage.sh update
```

**Support**: Refer to TROUBLESHOOTING.md for common issues.

---

**Deployment Complete!** 🎉
