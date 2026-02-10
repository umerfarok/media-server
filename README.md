# Docker Media Server

Complete, production-ready media automation stack with **Plex**, **Radarr**, **Sonarr**, **Prowlarr**, **NZBGet**, and **Overseerr**.

Fully Dockerized with consistent volume mappings, health checks, and optimized for NAS/VPS deployment.

---

## 🎯 Features

- ✅ **Complete automation**: Request → Search → Download → Import → Stream
- ✅ **Docker Compose**: One-command deployment
- ✅ **Consistent volume mappings**: No import failures
- ✅ **Health checks**: Automatic restart on failures
- ✅ **Clean baseline**: No duplicate installations
- ✅ **Production-ready**: Optimized settings and best practices
- ✅ **Remote access**: Plex accessible from anywhere
- ✅ **VPS-ready**: Works on Linux servers, NAS devices, and cloud VPS

---

## 📦 Stack Components

| Service | Purpose | Port |
|---------|---------|------|
| **Plex** | Media server & streaming | 32400 |
| **Overseerr** | Request management UI | 5055 |
| **Radarr** | Movie automation | 7878 |
| **Sonarr** | TV show automation | 8989 |
| **Prowlarr** | Indexer manager | 9696 |
| **NZBGet** | Usenet downloader | 6789 |

---

## 🏗️ Architecture

```
User → Overseerr
         ↓
    Radarr/Sonarr
         ↓
      Prowlarr → Indexers
         ↓
      NZBGet → Downloads
         ↓
    Radarr/Sonarr → /data/media/{movies,tv}
         ↓
      Plex → Stream to devices
```

---

## 📋 Requirements

### Minimum
- **OS**: Linux (Ubuntu/Debian recommended)
- **CPU**: 2 cores
- **RAM**: 2GB
- **Storage**: 20GB for Docker + configs
- **Docker**: 20.10+
- **Docker Compose**: v2.0+

### Recommended
- **CPU**: 4+ cores (for Plex transcoding)
- **RAM**: 4GB+
- **Storage**: 100GB+ for media (or separate disk/NAS)
- **Network**: Stable internet connection for downloads

### Prerequisites
- **Usenet provider** with active subscription
- **Indexers** (NZBGeek, NZBFinder, etc.)
- **Plex account** (free)

---

## 🚀 Quick Start

### 1. Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/media-server.git
cd media-server
```

### 2. Run Setup

```bash
chmod +x scripts/*.sh
sudo ./scripts/setup.sh
```

### 3. Configure Environment

```bash
cp .env.example .env
nano .env  # Update PUID, PGID, and TZ
```

### 4. Deploy

```bash
cd /opt/media-stack
docker compose up -d
```

### 5. Verify

```bash
./scripts/verify.sh
```

### 6. Configure Services

Follow **[CONFIGURATION.md](CONFIGURATION.md)** for step-by-step service configuration.

---

## 📖 Documentation

Comprehensive guides included:

| Document | Description |
|----------|-------------|
| **[DEPLOYMENT.md](DEPLOYMENT.md)** | VPS deployment guide from scratch |
| **[CONFIGURATION.md](CONFIGURATION.md)** | Step-by-step service configuration |
| **[VERIFICATION.md](VERIFICATION.md)** | End-to-end workflow testing |
| **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** | Common issues and solutions |

---

## 🎬 Complete Workflow

1. **User requests** movie/show in **Overseerr**
2. **Overseerr** sends request to **Radarr/Sonarr**
3. **Radarr/Sonarr** searches via **Prowlarr**
4. **Prowlarr** queries indexers and returns results
5. **Radarr/Sonarr** selects best release, sends to **NZBGet**
6. **NZBGet** downloads from Usenet
7. **Radarr/Sonarr** imports to `/data/media/{movies,tv}`
8. **Plex** scans and adds to library
9. **User streams** from Plex on any device

---

## 📂 Directory Structure

```
/opt/media-stack/              # Application stack
├── docker-compose.yml         # Main stack definition
├── .env                       # Environment configuration
├── config/                    # Service configurations
│   ├── plex/
│   ├── radarr/
│   ├── sonarr/
│   ├── prowlarr/
│   ├── nzbget/
│   └── overseerr/
└── scripts/                   # Management scripts
    ├── setup.sh
    ├── verify.sh
    └── manage.sh

/data/                         # Media and downloads
├── downloads/                 # NZBGet downloads
├── media/
│   ├── movies/               # Radarr movies
│   └── tv/                   # Sonarr TV shows
```

---

## 🔧 Management

### Using Management Script

```bash
./scripts/manage.sh start      # Start all services
./scripts/manage.sh stop       # Stop all services
./scripts/manage.sh restart    # Restart all services
./scripts/manage.sh status     # Show status
./scripts/manage.sh logs       # View all logs
./scripts/manage.sh logs radarr # View specific service
./scripts/manage.sh update     # Update images
./scripts/manage.sh backup     # Backup configs
./scripts/manage.sh clean      # Clean up Docker
```

### Using Docker Compose Directly

```bash
docker compose up -d           # Start stack
docker compose down            # Stop stack
docker compose ps              # Status
docker compose logs -f         # Follow logs
docker compose restart         # Restart stack
docker compose pull            # Update images
```

---

## 🌐 Access URLs

After deployment, access services at:

- **Plex**: `http://YOUR_IP:32400/web`
- **Overseerr**: `http://YOUR_IP:5055`
- **Radarr**: `http://YOUR_IP:7878`
- **Sonarr**: `http://YOUR_IP:8989`
- **Prowlarr**: `http://YOUR_IP:9696`
- **NZBGet**: `http://YOUR_IP:6789`

Replace `YOUR_IP` with your server's IP address.

---

## 🔒 Security Recommendations

1. **Enable authentication** on all services
2. **Use strong passwords**
3. **Configure firewall** (UFW/iptables)
4. **Consider reverse proxy** (Nginx/Traefik with SSL)
5. **Regular backups** of config directory
6. **Keep Docker updated**
7. **Use SSH keys** instead of passwords

---

## 🆘 Troubleshooting

Common issues:

| Issue | Solution |
|-------|----------|
| Container unhealthy | `docker compose restart [service]` |
| Permission denied | Check PUID/PGID in `.env`, fix ownership |
| Import failures | Verify volume mounts are consistent |
| Cannot connect to service | Use container names (`nzbget`, not `localhost`) |
| Port already in use | Change port in `docker-compose.yml` |

See **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** for detailed solutions.

---

## 📊 Monitoring

### View Container Status

```bash
docker compose ps
```

### Resource Usage

```bash
docker stats
```

### Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f radarr

# Last 100 lines
docker compose logs --tail=100 radarr
```

---

## 🔄 Updating

### Update All Images

```bash
cd /opt/media-stack
docker compose pull
docker compose up -d
```

### Update Specific Service

```bash
docker compose pull radarr
docker compose up -d radarr
```

### Rollback

```bash
# Use specific image version in docker-compose.yml
# Example: lscr.io/linuxserver/radarr:5.2.6
docker compose up -d
```

---

## 💾 Backup & Restore

### Backup

```bash
# Using management script
./scripts/manage.sh backup

# Manual backup
tar -czf media-stack-backup-$(date +%Y%m%d).tar.gz \
  /opt/media-stack/config/ \
  /opt/media-stack/.env \
  /opt/media-stack/docker-compose.yml
```

### Restore

```bash
# Extract backup
tar -xzf media-stack-backup-*.tar.gz -C /

# Restart stack
docker compose up -d
```

---

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

## 📝 License

This project is released under the MIT License.

---

## 🙏 Credits

Built with:
- [LinuxServer.io](https://www.linuxserver.io/) Docker images
- [Plex](https://www.plex.tv/)
- [Radarr](https://radarr.video/)
- [Sonarr](https://sonarr.tv/)
- [Prowlarr](https://prowlarr.com/)
- [NZBGet](https://nzbget.net/)
- [Overseerr](https://overseerr.dev/)

---

## 📧 Support

For questions or issues:

1. Check **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)**
2. Review container logs: `docker compose logs [service]`
3. Search existing GitHub issues
4. Open a new issue with:
   - System info (`docker --version`, `docker compose version`)
   - Container status (`docker compose ps`)
   - Relevant logs

---

## 🎯 Project Goals

This project delivers:

✅ **Clean baseline** - Fresh Docker setup, no duplicate installs  
✅ **Standardized mappings** - Consistent `/data` structure  
✅ **Production-ready** - Optimized for reliability and performance  
✅ **Complete automation** - Request-to-stream workflow  
✅ **Remote access** - Plex accessible from anywhere  
✅ **Comprehensive docs** - Deployment, configuration, troubleshooting  
✅ **Live verification** - End-to-end workflow testing  

---

## ⭐ Star History

If this project helps you, please consider starring it on GitHub!

---

**Built for reliable, automated media management.** 🎬🍿
# media-server
