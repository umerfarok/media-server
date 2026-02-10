# Troubleshooting Guide

Common issues and their solutions for the media stack.

---

## Table of Contents

1. [Container Issues](#container-issues)
2. [Permission Problems](#permission-problems)
3. [Import Failures](#import-failures)
4. [Connection Issues](#connection-issues)
5. [Download Problems](#download-problems)
6. [Plex Issues](#plex-issues)
7. [Performance Issues](#performance-issues)
8. [Logging and Debugging](#logging-and-debugging)

---

## Container Issues

### Container Not Starting or Keeps Restarting

**Check logs**:
```bash
docker compose logs [container-name]
```

**Common causes**:

1. **Port already in use**:
   ```bash
   sudo ss -tulpn | grep [port-number]
   ```
   Solution: Stop conflicting service or change port in docker-compose.yml

2. **Volume mount issues**:
   ```bash
   # Check if directories exist
   ls -la /data
   ls -la /opt/media-stack/config
   ```
   Solution: Create missing directories

3. **Insufficient resources**:
   ```bash
   free -h  # Check RAM
   df -h    # Check disk space
   ```
   Solution: Free up resources or upgrade server

### Container Shows "Unhealthy"

```bash
# Check health check logs
docker inspect [container-name] | grep -A 10 Health
```

**Fix**:
```bash
# Restart the container
docker compose restart [container-name]

# If persistent, recreate
docker compose up -d --force-recreate [container-name]
```

### All Containers Fail to Start

**Check Docker daemon**:
```bash
sudo systemctl status docker
```

**Restart Docker**:
```bash
sudo systemctl restart docker
docker compose up -d
```

---

## Permission Problems

### "Permission denied" in Logs

**Symptom**: Containers log permission errors, cannot write to directories.

**Diagnose**:
```bash
# Check ownership of data directories
ls -la /data
ls -la /data/media/movies
ls -la /data/media/tv
ls -la /data/downloads

# Check PUID/PGID in .env
cat /opt/media-stack/.env
```

**Fix**:
```bash
# Get your user's UID/GID
id

# Update .env with correct values
nano /opt/media-stack/.env

# Fix ownership of directories (use your UID:GID)
sudo chown -R 1000:1000 /data
sudo chown -R 1000:1000 /opt/media-stack/config

# Restart containers
docker compose down
docker compose up -d
```

### Cannot Write to Downloads Directory

```bash
# Verify NZBGet can write
docker exec nzbget touch /downloads/test.txt
docker exec nzbget ls -la /downloads/test.txt
docker exec nzbget rm /downloads/test.txt
```

If fails:
```bash
sudo chown -R 1000:1000 /data/downloads
docker compose restart nzbget
```

---

## Import Failures

### Radarr/Sonarr Cannot Import Downloaded Files

**Symptom**: Download completes, but Radarr/Sonarr doesn't import, shows error in logs.

**Check 1: Volume mounts**:
```bash
# Radarr should see /data
docker exec radarr ls -la /data/downloads

# NZBGet should see same path
docker exec nzbget ls -la /downloads
```

**Problem**: Path mismatch. 

**Solution**: Ensure both map to same host directory:
- Radarr: `/data/downloads` → Host: `/data/downloads`
- NZBGet: `/downloads` → Host: `/data/downloads`

**Check 2: Category in download client settings**:
- Radarr's download client should use category: `Movies`
- Sonarr's download client should use category: `TV`
- These must match NZBGet categories

**Check 3: Permissions on completed downloads**:
```bash
# Check ownership of downloaded files
ls -la /data/downloads/completed/
```

Should match PUID:PGID. If not:
```bash
sudo chown -R 1000:1000 /data/downloads
docker compose restart radarr sonarr
```

**Check 4: File naming**:
- Ensure files have proper naming (not corrupted/incomplete)
- Check NZBGet history for post-processing errors

### "Path does not exist" Error

**In Radarr/Sonarr logs**:

```bash
docker compose logs radarr | grep -i "path"
```

**Fix root folder**:
1. Open Radarr/Sonarr
2. Settings → Media Management → Root Folders
3. Delete wrong path
4. Add correct path: `/data/media/movies` (Radarr) or `/data/media/tv` (Sonarr)
5. Save

---

## Connection Issues

### Radarr/Sonarr Cannot Connect to NZBGet

**Symptom**: "Unable to connect to NZBGet" in download client test.

**Check 1: Container connectivity**:
```bash
docker exec radarr ping -c 3 nzbget
docker exec radarr wget -qO- http://nzbget:6789
```

If fails, check if containers are on same network:
```bash
docker network inspect media-stack_media-network
```

**Check 2: NZBGet credentials**:
- Hostname: `nzbget` (NOT `localhost` or IP)
- Port: `6789`
- Username: `nzbget`
- Password: Your NZBGet password (check in NZBGet settings)

**Check 3: NZBGet is running**:
```bash
docker compose ps nzbget
```

### Prowlarr Cannot Connect to Radarr/Sonarr

**Symptom**: "Unable to connect to Radarr" when testing app.

**Fix**:
- Radarr URL: `http://radarr:7878` (NOT `localhost`)
- Sonarr URL: `http://sonarr:8989`
- API Key: Copy exact key from Radarr/Sonarr → Settings → General → Security
- Make sure no extra spaces in API key

### Overseerr Cannot Connect to Services

**Radarr/Sonarr connection fails**:
- Hostname: `radarr` or `sonarr` (NOT `localhost`)
- Port: `7878` (Radarr), `8989` (Sonarr)
- API Key: Exact key from service
- Base URL: Leave empty unless using reverse proxy

### Cannot Access Web UI from Browser

**Symptom**: "Connection refused" or "Unable to connect".

**Check 1: Container is running**:
```bash
docker compose ps
```

**Check 2: Port is bound**:
```bash
sudo ss -tulpn | grep [port]
```

**Check 3: Firewall**:
```bash
sudo ufw status
sudo ufw allow [port]/tcp
sudo ufw reload
```

**Check 4: Correct IP**:
- Use server's IP, not `localhost` (unless browsing from server)
- Find IP: `ip addr show` or `hostname -I`

---

## Download Problems

### NZBGet Not Downloading

**Check 1: Usenet server configuration**:
- Settings → News-Servers
- Verify host, port, username, password
- Test connection

**Check 2: NZB file sent to NZBGet**:
- Check NZBGet history
- If no NZBs appearing, problem is with Radarr/Sonarr sending them

**Check 3: Disk space**:
```bash
df -h /data
```

If full, free up space.

### Prowlarr Indexers Failing

**Symptom**: Red X on indexers, or "No results found" for all searches.

**Fix 1: Expired API keys**:
- Check indexer account is active
- Regenerate API keys if needed
- Update in Prowlarr

**Fix 2: Indexer down**:
- Check indexer website directly
- Wait for it to come back online
- Use alternative indexers

**Fix 3: Rate limiting**:
- You may have hit indexer's rate limit
- Wait a few minutes
- Reduce number of searches

### Radarr/Sonarr Not Finding Releases

**Check 1: Indexers in Prowlarr**:
- Ensure indexers are working (green checkmark)
- Sync indexers to Radarr/Sonarr

**Check 2: Quality profile**:
- Radarr/Sonarr → Settings → Profiles
- Ensure profile allows the quality you're looking for
- Not too restrictive

**Check 3: Manual search**:
- In Radarr/Sonarr, go to movie/show
- Click magnifying glass (manual search)
- See if releases appear
- If yes: Profile issue. If no: Indexer issue.

---

## Plex Issues

### Plex Not Showing New Media

**Solution 1: Manual scan**:
1. Open Plex
2. Go to library (Movies or TV)
3. Click "..." → Scan Library Files

**Solution 2: Check library path**:
- Settings → Libraries → [Library] → Edit
- Ensure path is `/data/media/movies` or `/data/media/tv`
- These must match Radarr/Sonarr root folders

**Solution 3: Verify files exist**:
```bash
docker exec plex ls -la /data/media/movies
docker exec plex ls -la /data/media/tv
```

If files visible, but Plex doesn't see them:
```bash
# Restart Plex
docker compose restart plex
```

### Plex Remote Access Not Working

**Symptom**: "Not available outside your network"

**Fix 1: Port forwarding**:
- Router must forward port 32400 → server internal IP
- Check router settings

**Fix 2: Firewall**:
```bash
sudo ufw allow 32400/tcp
sudo ufw reload
```

**Fix 3: Plex settings**:
- Settings → Remote Access
- Disable and re-enable
- Manually specify public port: 32400
- Click "Retry"

**Fix 4: Check if port is listening**:
```bash
sudo ss -tulpn | grep 32400
```

**Test from external network**:
```bash
# From external machine
telnet YOUR_PUBLIC_IP 32400
```

Should connect. If not, port forwarding issue.

### Plex Transcoding Issues

**Symptom**: Playback stutters, buffering.

**Fix 1: Transcoding directory**:
- Settings → Transcoder
- Default `/tmp` is fine
- Ensure sufficient space:
  ```bash
  df -h /tmp
  ```

**Fix 2: Hardware acceleration** (if available):
- Settings → Transcoder
- Enable hardware transcoding (Intel Quick Sync, NVIDIA, etc.)
- Requires passing GPU to container (advanced)

**Fix 3: Adjust quality**:
- Plex client → Settings → Quality
- Lower quality for remote streaming
- Or ensure you have sufficient upload bandwidth

---

## Performance Issues

### Slow Web Interfaces

**Check system resources**:
```bash
docker stats
top
htop  # If installed
```

**High CPU/Memory**:
- May be during intensive operations (scanning, importing)
- If persistent, server may be underpowered

**Disk I/O high**:
```bash
sudo iotop  # If installed
```
- Normal during downloads/imports
- If persistent, consider faster storage (SSD)

### Downloads Slow

**Check 1: NZBGet connection limit**:
- Settings → News-Servers
- Increase connections (check provider limit)

**Check 2: Network bandwidth**:
- Run speed test on server
- Verify you have sufficient download speed

**Check 3: NZBGet speed limit**:
- Settings → Connection
- Remove or increase rate limit

### High Resource Usage

**Docker consuming too much**:
```bash
# Clean up unused resources
docker system prune -f

# Remove unused images
docker image prune -a

# Check logs aren't filling disk
du -sh /var/lib/docker/
```

---

## Logging and Debugging

### Enable Debug Logging

**Radarr/Sonarr**:
1. Settings → General
2. Log Level: `Debug`
3. Save

**Prowlarr**:
1. Settings → General
2. Log Level: `Debug`

**NZBGet**:
1. Settings → Logging
2. DetailTarget: `Both`

### View Logs

```bash
# Real-time logs
docker compose logs -f [service]

# Last 100 lines
docker compose logs --tail=100 [service]

# Save logs to file
docker compose logs [service] > /tmp/service.log
```

### Common Log Locations Inside Containers

```bash
# Radarr
docker exec radarr cat /config/logs/radarr.txt

# Sonarr
docker exec sonarr cat /config/logs/sonarr.txt

# Prowlarr
docker exec prowlarr cat /config/logs/prowlarr.txt

# NZBGet
docker exec nzbget cat /config/nzbget.log
```

### Network Debugging

**Test DNS resolution**:
```bash
docker exec radarr nslookup nzbget
docker exec radarr ping nzbget
```

**Test HTTP connectivity**:
```bash
docker exec radarr wget -qO- http://nzbget:6789
docker exec radarr curl -v http://nzbget:6789
```

**Check network**:
```bash
docker network ls
docker network inspect media-stack_media-network
```

### Reset a Service (Nuclear Option)

**Warning**: This deletes configuration for that service.

```bash
# Stop stack
docker compose down

# Remove service config
sudo rm -rf /opt/media-stack/config/[service]

# Restart
docker compose up -d

# Reconfigure service from scratch
```

---

## Emergency Recovery

### Complete Stack Reset

**Full nuclear option** - starts completely fresh:

```bash
# Stop and remove containers
cd /opt/media-stack
docker compose down

# Remove all configs (CAUTION: This deletes all settings)
sudo rm -rf /opt/media-stack/config/*

# Restart
docker compose up -d

# Reconfigure all services from scratch using CONFIGURATION.md
```

**Media files in `/data/media/` are preserved.**

### Backup Before Reset

```bash
# Backup configs
sudo tar -czf ~/media-stack-backup-$(date +%Y%m%d).tar.gz /opt/media-stack/config/

# Restore later if needed
sudo tar -xzf ~/media-stack-backup-*.tar.gz -C /
```

---

## Getting Help

### Information to Gather

When asking for help, provide:

1. **Docker Compose version**:
   ```bash
   docker compose version
   ```

2. **Container status**:
   ```bash
   docker compose ps
   ```

3. **Relevant logs**:
   ```bash
   docker compose logs [service]
   ```

4. **System info**:
   ```bash
   uname -a
   df -h
   free -h
   ```

5. **Network info**:
   ```bash
   docker network inspect media-stack_media-network
   ```

### Useful Commands Reference

```bash
# Container management
docker compose up -d          # Start stack
docker compose down           # Stop stack
docker compose restart        # Restart stack
docker compose ps             # Status
docker compose logs -f        # Follow logs

# Troubleshooting
docker exec [container] bash  # Shell into container
docker inspect [container]    # Detailed info
docker stats                  # Resource usage

# Cleanup
docker system prune -f        # Clean unused resources
docker volume prune           # Remove unused volumes
docker network prune          # Remove unused networks

# Backup
tar -czf backup.tar.gz /opt/media-stack/config/

# Restore
tar -xzf backup.tar.gz -C /
```

---

## Still Having Issues?

1. Check if issue is documented in official Docker Hub pages:
   - [LinuxServer.io Documentation](https://docs.linuxserver.io/)

2. Search existing issues on GitHub:
   - Radarr, Sonarr, Prowlarr, etc. GitHub repositories

3. Community forums:
   - /r/selfhosted
   - /r/Radarr, /r/Sonarr
   - LinuxServer.io Discord

4. Review logs carefully - error messages usually indicate the problem
