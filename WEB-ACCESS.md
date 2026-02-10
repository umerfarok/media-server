# 🌐 Media Server - Web Interface Quick Access

## Local Testing (Current - Windows)

All services are **currently running** and accessible on your local machine:

| Service | URL | Status | Purpose |
|---------|-----|--------|---------|
| **Prowlarr** | http://localhost:9696 | ✅ Running | Indexer Management |
| **Radarr** | http://localhost:7878 | ✅ Running | Movie Automation |
| **Sonarr** | http://localhost:8989 | ✅ Running | TV Show Automation |
| **NZBGet** | http://localhost:6789 | ✅ Running | Download Client |
| **Overseerr** | http://localhost:5055 | ✅ Running | Request Management |
| **Plex** | http://localhost:32400/web | ✅ Running | Media Server |

### First-Time Access
- Most services will show a setup wizard on first access
- NZBGet default credentials: `admin` / `tegbzn6789`
- Overseerr requires Plex sign-in during setup

---

## Production (VPS Deployment)

Once deployed to VPS, replace `localhost` with your **VPS IP address**:

| Service | URL Template | Example |
|---------|--------------|---------|
| **Prowlarr** | `http://YOUR_VPS_IP:9696` | `http://203.0.113.50:9696` |
| **Radarr** | `http://YOUR_VPS_IP:7878` | `http://203.0.113.50:7878` |
| **Sonarr** | `http://YOUR_VPS_IP:8989` | `http://203.0.113.50:8989` |
| **NZBGet** | `http://YOUR_VPS_IP:6789` | `http://203.0.113.50:6789` |
| **Overseerr** | `http://YOUR_VPS_IP:5055` | `http://203.0.113.50:5055` |
| **Plex** | `http://YOUR_VPS_IP:32400/web` | `http://203.0.113.50:32400/web` |

### Finding Your VPS IP
```bash
# On VPS, run:
curl ifconfig.me

# Or:
ip addr show | grep "inet " | grep -v 127.0.0.1
```

---

## 🔒 Recommended: Reverse Proxy Setup

For production, consider using Caddy or Nginx for HTTPS and custom domains:

### Example with Caddy (Automatic HTTPS)
```caddyfile
overseerr.yourdomain.com {
    reverse_proxy localhost:5055
}

plex.yourdomain.com {
    reverse_proxy localhost:32400
}
```

### Benefits
- ✅ Automatic HTTPS certificates (Let's Encrypt)
- ✅ Custom domain names (overseerr.yourdomain.com)
- ✅ Hide port numbers
- ✅ Better security with SSL/TLS

---

## 📱 Mobile Access

### Plex Mobile Apps
- **iOS**: Plex app from App Store
- **Android**: Plex app from Play Store
- **Configuration**: Sign in with same Plex account, server auto-discovered

### Overseerr Mobile
- Access via mobile browser: `http://YOUR_VPS_IP:5055`
- Or add to home screen as PWA (Progressive Web App)

---

## 🛡️ Firewall Configuration

### Required Ports for External Access
```bash
# Essential (minimum for operation)
sudo ufw allow 32400/tcp comment "Plex"
sudo ufw allow 5055/tcp comment "Overseerr"

# Optional Plex features (discovery, DLNA, etc.)
sudo ufw allow 1900/udp comment "Plex DLNA"
sudo ufw allow 5353/udp comment "Plex Bonjour"
sudo ufw allow 8324/tcp comment "Plex Roku"
sudo ufw allow 32410:32414/udp comment "Plex GDM"
sudo ufw allow 32469/tcp comment "Plex DLNA"

# Internal services (optional, for remote administration)
sudo ufw allow 9696/tcp comment "Prowlarr"
sudo ufw allow 7878/tcp comment "Radarr"
sudo ufw allow 8989/tcp comment "Sonarr"
sudo ufw allow 6789/tcp comment "NZBGet"
```

**Security Note**: Only expose ports you actually need. Internal services (Prowlarr, Radarr, Sonarr, NZBGet) can stay behind firewall if only accessed locally.

---

## 🔧 Service Management via Web

### Management Tasks

#### Prowlarr (Port 9696)
- Add indexers (usenet/torrent sources)
- Sync indexers to Radarr/Sonarr
- Monitor indexer health
- View/test indexer searches

#### Radarr (Port 7878)
- Add movies to wanted list
- Configure quality profiles
- Manage download clients (NZBGet)
- View import history
- Configure root folder: `/data/media/movies`

#### Sonarr (Port 8989)
- Add TV shows to wanted list
- Configure quality profiles
- Manage download clients (NZBGet)
- View import history
- Configure root folder: `/data/media/tv`

#### NZBGet (Port 6789)
- Monitor active downloads
- View download queue
- Configure news servers
- Set download categories
- View download history

#### Overseerr (Port 5055)
- User-facing request interface
- Request movies/TV shows
- View request status
- Manage user permissions
- Configure approval workflows

#### Plex (Port 32400)
- Stream media library
- Manage users/sharing
- Configure remote access
- View playback activity
- Organize libraries

---

## 🔍 Health Check URLs (API)

For monitoring/automation:

```bash
# Prowlarr
curl http://localhost:9696/ping
# Returns: {"status": "OK"}

# Radarr
curl http://localhost:7878/api/v3/health -H "X-Api-Key: YOUR_API_KEY"

# Sonarr
curl http://localhost:8989/api/v3/health -H "X-Api-Key: YOUR_API_KEY"

# NZBGet
curl http://localhost:6789/jsonrpc -d '{"method":"version"}' -H "Content-Type: application/json"

# Plex
curl http://localhost:32400/identity
```

---

## 📊 Monitoring Dashboard (Optional)

Consider adding monitoring tools:

### Uptime Kuma
```yaml
# Add to docker-compose.yml
uptime-kuma:
  image: louislam/uptime-kuma:latest
  container_name: uptime-kuma
  volumes:
    - ./config/uptime-kuma:/app/data
  ports:
    - "3001:3001"
  restart: unless-stopped
```

Access: http://YOUR_VPS_IP:3001

### Monitor These Endpoints
- Plex: `http://localhost:32400/identity`
- Prowlarr: `http://localhost:9696/ping`
- Radarr: `http://localhost:7878`
- Sonarr: `http://localhost:8989`
- NZBGet: `http://localhost:6789`
- Overseerr: `http://localhost:5055`

---

## 🚨 Troubleshooting Access Issues

### Can't access service web interface

1. **Check container is running**
   ```bash
   docker ps | grep [service-name]
   ```

2. **Check container logs**
   ```bash
   docker compose logs [service-name]
   ```

3. **Verify port binding**
   ```bash
   docker compose ps
   # Look for PORT column: 0.0.0.0:9696->9696/tcp
   ```

4. **Test from VPS directly**
   ```bash
   curl -I http://localhost:9696
   # Should return HTTP 200 or 401
   ```

5. **Check firewall**
   ```bash
   sudo ufw status
   # Verify ports are allowed
   ```

6. **Check if port is listening**
   ```bash
   sudo netstat -tulpn | grep :9696
   ```

### Getting "Connection Refused"

- Container not started: `docker compose up -d`
- Health check failing: `docker compose ps` (check STATUS column)
- Wrong IP/port: Verify with `docker compose ps`

### Getting "Timeout"

- Firewall blocking: `sudo ufw allow [PORT]/tcp`
- VPS provider firewall: Check cloud provider's security groups
- Wrong VPS IP: Run `curl ifconfig.me` on VPS

---

## 📖 Quick Setup Order

After starting services, configure in this order:

1. **Prowlarr** → Add indexers first
2. **NZBGet** → Configure news servers
3. **Radarr** → Connect to Prowlarr & NZBGet
4. **Sonarr** → Connect to Prowlarr & NZBGet
5. **Plex** → Add media libraries
6. **Overseerr** → Connect to Plex, Radarr, Sonarr

**Estimated time**: 30-45 minutes for complete configuration

---

## 🎯 Current Status

### ✅ Local Test Environment (Windows)
- All 6 services running and healthy
- Web interfaces accessible on localhost
- Ready for configuration testing

### ⏳ Production VPS Deployment
- Repository ready: https://github.com/umerfarok/media-server
- Deployment scripts prepared
- Documentation complete
- Awaiting VPS deployment

---

## 📞 Quick Reference

**View all services**: `docker compose ps`  
**Restart service**: `docker compose restart [service-name]`  
**View logs**: `docker compose logs -f [service-name]`  
**Stop all**: `docker compose down`  
**Start all**: `docker compose up -d`

**Service names**: `prowlarr`, `radarr`, `sonarr`, `nzbget`, `overseerr`, `plex`

---

**Last Updated**: $(Get-Date)  
**Local Test Status**: ✅ ALL SERVICES OPERATIONAL
