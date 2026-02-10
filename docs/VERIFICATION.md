# End-to-End Verification Guide

This guide provides complete verification procedures to ensure the media stack is working correctly.

---

## Table of Contents

1. [Pre-Verification Checklist](#pre-verification-checklist)
2. [Container Health Check](#container-health-check)
3. [Volume Mount Verification](#volume-mount-verification)
4. [Service Connectivity Test](#service-connectivity-test)
5. [Complete Workflow Test](#complete-workflow-test)
6. [Remote Access Verification](#remote-access-verification)
7. [Performance Check](#performance-check)

---

## Pre-Verification Checklist

Before starting tests, ensure:

- [ ] All containers are running (`docker compose ps`)
- [ ] All services are accessible in browser
- [ ] Basic authentication is configured
- [ ] API keys are exchanged between services
- [ ] Indexers are added and working in Prowlarr
- [ ] Usenet credentials configured in NZBGet

---

## Container Health Check

### Check Container Status

```bash
cd /opt/media-stack
docker compose ps
```

Expected output - all containers should show "Up" and healthy:

```
NAME         STATUS
nzbget       Up (healthy)
overseerr    Up
plex         Up
prowlarr     Up (healthy)
radarr       Up (healthy)
sonarr       Up (healthy)
```

### Check Container Logs

```bash
# Check for errors in logs
docker compose logs prowlarr | grep -i error
docker compose logs radarr | grep -i error
docker compose logs sonarr | grep -i error
docker compose logs nzbget | grep -i error
```

If no errors appear, continue to next step.

### Resource Usage

```bash
docker stats --no-stream
```

Verify containers are using reasonable resources (not stuck at 100% CPU).

---

## Volume Mount Verification

### Verify Mounts in Each Container

**Radarr**:
```bash
docker exec radarr ls -la /data
docker exec radarr ls -la /data/media/movies
docker exec radarr ls -la /data/downloads
```

**Sonarr**:
```bash
docker exec sonarr ls -la /data
docker exec sonarr ls -la /data/media/tv
docker exec sonarr ls -la /data/downloads
```

**NZBGet**:
```bash
docker exec nzbget ls -la /downloads
docker exec nzbget ls -la /downloads/completed
```

**Plex**:
```bash
docker exec plex ls -la /data/media
docker exec plex ls -la /data/media/movies
docker exec plex ls -la /data/media/tv
```

### Verify Permissions

All directories should be readable/writable by the PUID/PGID specified in `.env`:

```bash
# Check ownership on host
ls -la /data/media/movies
ls -la /data/media/tv
ls -la /data/downloads

# Should match PUID:PGID from .env
```

If permissions are wrong:
```bash
# Fix permissions (use your actual UID:GID)
sudo chown -R 1000:1000 /data
```

---

## Service Connectivity Test

### Test Inter-Container Communication

**From Radarr to NZBGet**:
```bash
docker exec radarr wget -qO- http://nzbget:6789
```

Should return HTML content (not "failed" or "timeout").

**From Sonarr to NZBGet**:
```bash
docker exec sonarr wget -qO- http://nzbget:6789
```

**From Overseerr to Radarr**:
```bash
docker exec overseerr wget -qO- http://radarr:7878
```

**From Overseerr to Sonarr**:
```bash
docker exec overseerr wget -qO- http://sonarr:8989
```

### Test Prowlarr Indexers

1. Open Prowlarr: `http://YOUR_IP:9696`
2. Go to **Indexers**
3. For each indexer, click **Test**
4. All should show green checkmark ✅

### Test Download Client in Radarr/Sonarr

**In Radarr**:
1. Go to **Settings** → **Download Clients**
2. Find NZBGet, click **Test**
3. Should succeed ✅

**In Sonarr**:
1. Go to **Settings** → **Download Clients**
2. Find NZBGet, click **Test**
3. Should succeed ✅

### Test Radarr/Sonarr in Overseerr

**In Overseerr**:
1. Go to **Settings** → **Services**
2. Test Radarr connection - should succeed ✅
3. Test Sonarr connection - should succeed ✅

---

## Complete Workflow Test

This is the **main acceptance criteria** - complete end-to-end test.

### Prepare Test Environment

1. Ensure you have **valid Usenet provider** with available connections
2. Ensure **indexers are working** in Prowlarr
3. Take note of starting state:
   ```bash
   # Count current media files
   find /data/media/movies -type f | wc -l
   find /data/media/tv -type f | wc -l
   ```

---

### Test 1: Request Movie via Overseerr

1. **Make Request**:
   - Open Overseerr: `http://YOUR_IP:5055`
   - Go to **Discover** or **Movies**
   - Search for a **short, recent movie** (avoid huge files for faster test)
   - Click on the movie
   - Click **Request**
   - Confirm request

2. **Monitor Radarr**:
   - Open Radarr: `http://YOUR_IP:7878`
   - Go to **Activity** → **Queue**
   - Should see movie appear within seconds
   - Status: "Searching" → "Downloading"

3. **Monitor Prowlarr**:
   - Open Prowlarr: `http://YOUR_IP:9696`
   - Go to **History**
   - Should see search queries for the movie
   - Verify indexers are returning results

4. **Monitor NZBGet**:
   - Open NZBGet: `http://YOUR_IP:6789`
   - Go to **Downloads** tab
   - Should see NZB file downloading
   - Monitor progress (Speed, ETA, etc.)

5. **Wait for Completion**:
   - Wait for download to reach 100%
   - NZBGet will process and move to completed folder
   - Radarr will detect completion and start import

6. **Verify Import**:
   - In Radarr → **Activity** → **Queue**
   - Status should change to "Importing"
   - Then item disappears from queue (success!)
   - Check **Movies** tab - movie should show with file

7. **Verify File System**:
   ```bash
   # Check that file was created
   ls -lh /data/media/movies/
   find /data/media/movies -type f -mmin -10  # Files modified in last 10 min
   ```

8. **Verify in Plex**:
   - Open Plex: `http://YOUR_IP:32400/web`
   - Go to **Movies** library
   - Refresh library if needed (usually auto-scans)
   - Movie should appear with poster/metadata ✅
   - Click movie and try to play
   - Should play successfully ✅

---

### Test 2: Request TV Show via Overseerr

1. **Make Request**:
   - In Overseerr, search for a TV show
   - Request **one season** or **specific episodes** (not all seasons)
   - Confirm request

2. **Monitor Sonarr**:
   - Open Sonarr: `http://YOUR_IP:8989`
   - Go to **Activity** → **Queue**
   - Episodes should appear
   - Status: "Searching" → "Downloading"

3. **Monitor Downloads**:
   - Same process as movies
   - Check Prowlarr history
   - Check NZBGet downloads

4. **Wait for Completion**:
   - Downloads complete
   - Sonarr imports to `/data/media/tv/`

5. **Verify File System**:
   ```bash
   ls -lh /data/media/tv/
   find /data/media/tv -type f -mmin -10
   ```

6. **Verify in Plex**:
   - Go to **TV Shows** library
   - Show should appear with correct season/episodes
   - Play an episode - should work ✅

---

### Expected Timeline

For a small test file (~1-2GB):
- Request → Radarr/Sonarr: **< 5 seconds**
- Search indexers: **5-10 seconds**
- Download: **2-10 minutes** (depends on your connection)
- Import: **< 1 minute**
- Plex scan: **< 2 minutes**

**Total: ~5-15 minutes** for complete workflow.

---

## Remote Access Verification

This verifies Plex remote access works from **outside your network**.

### Method 1: Plex Web Interface

1. **Check Plex Remote Access Settings**:
   - In Plex, go to **Settings** → **Remote Access**
   - Should show: "✅ Fully accessible outside your network"
   - Note the public port (should be 32400)

2. **Test from External Device**:
   - Use mobile data (turn off WiFi) or external network
   - Open Plex app or web: `https://app.plex.tv`
   - Sign in
   - Select your server
   - Should connect successfully ✅
   - Play a movie/episode
   - Should stream without issues ✅

### Method 2: Direct URL Test

From external network:
```
http://YOUR_PUBLIC_IP:32400/web
```

Should redirect to Plex and allow sign-in.

### Verify Port Forwarding

On your server:
```bash
# Check if port is listening
sudo ss -tulpn | grep 32400
```

On your router:
- Ensure port 32400 is forwarded to server's internal IP

### Troubleshooting Remote Access

If remote access fails:

1. **Check firewall**:
   ```bash
   sudo ufw status
   sudo ufw allow 32400/tcp
   ```

2. **Check router port forwarding**:
   - Forward external port 32400 → internal IP:32400

3. **Force refresh in Plex**:
   - Settings → Remote Access
   - Disable and re-enable

---

## Performance Check

### Download Speed Test

In NZBGet:
1. Download a test file
2. Monitor download speed
3. Should reach near your connection limit

### Plex Streaming Test

1. Play different quality files
2. Try direct play vs. transcoding
3. Monitor Plex dashboard for active streams

### System Resources

```bash
# CPU and memory usage
docker stats

# Disk usage
df -h /data

# Disk I/O
sudo iotop  # If installed
```

---

## Final Checklist

Use this checklist to confirm everything is working:

### Infrastructure
- [ ] All 6 containers running and healthy
- [ ] All volume mounts accessible from containers
- [ ] Proper permissions on /data directories
- [ ] No errors in container logs

### Service Connectivity
- [ ] Radarr can connect to NZBGet ✅
- [ ] Sonarr can connect to NZBGet ✅
- [ ] Prowlarr synced to Radarr ✅
- [ ] Prowlarr synced to Sonarr ✅
- [ ] Overseerr can connect to Radarr ✅
- [ ] Overseerr can connect to Sonarr ✅
- [ ] Overseerr can connect to Plex ✅

### Complete Workflow
- [ ] Overseerr request → Radarr → Search → Download → Import → Plex ✅
- [ ] Overseerr request → Sonarr → Search → Download → Import → Plex ✅
- [ ] Media files appear in correct directories ✅
- [ ] Plex automatically scans and adds media ✅
- [ ] Media playback works in Plex ✅

### Remote Access
- [ ] Plex shows "Fully accessible outside your network" ✅
- [ ] Can access Plex from external network ✅
- [ ] Can stream media from external network ✅

---

## Verification Commands Summary

Quick reference for verification:

```bash
# Container status
docker compose ps

# Check logs
docker compose logs -f

# Check mounts
docker exec radarr ls -la /data
docker exec sonarr ls -la /data
docker exec plex ls -la /data/media

# Check connectivity
docker exec radarr wget -qO- http://nzbget:6789
docker exec sonarr wget -qO- http://nzbget:6789

# Check permissions
ls -la /data/media/movies
ls -la /data/media/tv
ls -la /data/downloads

# Check ports
sudo ss -tulpn | grep -E '(9696|7878|8989|6789|5055|32400)'

# Monitor resources
docker stats

# Find recent files
find /data/media -type f -mmin -30
```

---

## Success Criteria

✅ **Verification Passed** if:

1. All containers healthy
2. All service connections working
3. Request → Download → Import → Plex workflow completes successfully
4. Media appears in Plex and plays
5. Remote access works from external network

🎉 **Stack is fully operational!**

---

## Next Steps

- Review [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for common issues
- Set up automated backups
- Configure additional features (notifications, etc.)
- Add more content!
