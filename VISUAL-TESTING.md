# 🎬 Visual Testing Guide - Quick Start

## ✅ Services are Running!

All 6 services are now accessible on your local machine. Click the links below to open each web interface:

---

## 🌐 Open These URLs in Your Browser

### **1. Prowlarr** - Indexer Manager
**URL**: http://localhost:9696  
**What to expect**: Setup wizard or dashboard  
**First time**: Create admin user, then add indexers (usenet/torrent sources)

### **2. Radarr** - Movie Automation
**URL**: http://localhost:7878  
**What to expect**: Setup wizard  
**First time**: 
- Add Prowlarr as indexer source
- Add NZBGet as download client
- Set root folder: `/data/media/movies`

### **3. Sonarr** - TV Show Automation
**URL**: http://localhost:8989  
**What to expect**: Setup wizard  
**First time**:
- Add Prowlarr as indexer source
- Add NZBGet as download client  
- Set root folder: `/data/media/tv`

### **4. NZBGet** - Download Client
**URL**: http://localhost:6789  
**What to expect**: Login page  
**Default credentials**: 
- Username: `admin`
- Password: `tegbzn6789`

### **5. Overseerr** - Request Management (User Interface)
**URL**: http://localhost:5055  
**What to expect**: Setup wizard  
**First time**:
- Sign in with Plex account
- Connect to Radarr and Sonarr
- Configure request settings

### **6. Plex** - Media Server
**URL**: http://localhost:32400/web  
**What to expect**: Plex web interface  
**First time**:
- Sign in with Plex account
- Add movie library: `/data/media/movies`
- Add TV library: `/data/media/tv`

---

## 🎯 Visual Testing Checklist

### Phase 1: Access Check (5 minutes)
- [ ] Open each URL above - all should load without errors
- [ ] Prowlarr shows web interface (setup wizard or dashboard)
- [ ] Radarr shows web interface (setup wizard)
- [ ] Sonarr shows web interface (setup wizard)
- [ ] NZBGet shows login page
- [ ] Overseerr shows setup wizard
- [ ] Plex shows web interface

### Phase 2: Container Health (Optional)
Open PowerShell and check status:
```powershell
docker compose ps
```
All services should show "Up" and "Healthy" status.

### Phase 3: Configuration Test (15-30 minutes)
Once all interfaces load, you can configure them:

1. **Prowlarr** → Add some indexers (even test/free ones)
2. **NZBGet** → Configure news server (or skip for now)
3. **Radarr** → Connect to Prowlarr and NZBGet
4. **Sonarr** → Connect to Prowlarr and NZBGet
5. **Plex** → Add media libraries
6. **Overseerr** → Connect to Plex, Radarr, Sonarr

---

## 🔄 Quick Commands

### View logs for any service
```powershell
docker compose logs -f [service-name]
```
Example: `docker compose logs -f radarr`

### Restart a service
```powershell
docker compose restart [service-name]
```

### Stop all services
```powershell
docker compose down
```

### Start all services again
```powershell
docker compose up -d
```

### Check what's running
```powershell
docker compose ps
```

---

## 🎨 What to Look For

### Good Signs ✅
- Web interfaces load quickly
- Setup wizards appear on first access
- Services can communicate with each other
- No error messages in UI

### Issues to Check ❌
- "Connection refused" - service not started
- "504 Gateway Timeout" - service still starting (wait 30 seconds)
- White/blank page - try refreshing after a minute
- Login errors - check default credentials above

---

## 📊 Visual Tour

### Prowlarr Dashboard
You'll see:
- List of indexers you've added
- Sync status with Radarr/Sonarr
- Search history
- Settings menu

### Radarr/Sonarr
You'll see:
- Movie/TV show library (empty at first)
- Calendar view of upcoming releases
- Activity/queue section (for downloads)
- Settings to connect services

### NZBGet
You'll see:
- Download queue
- Speed/bandwidth graphs
- Download history
- Configuration options

### Overseerr
You'll see:
- Popular movies/TV shows to request
- Search functionality
- Request status dashboard
- User management

### Plex
You'll see:
- Your media libraries (movies/TV)
- Recently added content
- Playback interface
- Settings and sharing options

---

## 🚀 Next Steps After Visual Testing

Once you've confirmed all web interfaces are accessible:

1. **Configure each service** (follow setup wizards)
2. **Test the workflow**:
   - Request a movie in Overseerr
   - Verify it appears in Radarr
   - Watch it download in NZBGet
   - See it import to Plex

3. **Deploy to VPS** when ready using the VPS-GUIDE.md

---

## 🛑 Stop Testing

When done testing locally:
```powershell
docker compose down
```

This will stop all containers but preserve your configuration in the `config/` folders.

---

**Current Status**: ✅ All services running and ready to test!

**Tip**: Keep this terminal open so you can see any errors, or open a new terminal to run docker commands while testing.
