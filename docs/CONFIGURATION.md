# Service Configuration Guide

Complete step-by-step configuration for all services in the correct order.

> **⚠️ CRITICAL**: Follow this order to avoid broken connections. Each service depends on the previous ones.

---

## Configuration Order

1. [NZBGet](#1-nzbget---download-client) - Download client
2. [Prowlarr](#2-prowlarr---indexer-manager) - Indexer manager
3. [Radarr](#3-radarr---movie-manager) - Movie automation
4. [Sonarr](#4-sonarr---tv-show-manager) - TV show automation
5. [Plex](#5-plex---media-server) - Media server
6. [Overseerr](#6-overseerr---request-manager) - Request interface

---

## 1. NZBGet - Download Client

**Access**: `http://YOUR_SERVER_IP:6789`

**Default Credentials**: 
- Username: `nzbget`
- Password: `tegbzn6789`

### Initial Setup

1. **Change Password**
   - Go to **Settings** → **Security**
   - Change `ControlPassword`
   - Save all changes (bottom right)

2. **Configure Download Paths**
   - Go to **Settings** → **Paths**
   - Ensure `MainDir` is `/downloads`
   - `DestDir` should be `/downloads/completed`
   - `InterDir` should be `/downloads/intermediate`
   - Save changes

3. **Add Usenet Provider**
   - Go to **Settings** → **News-Servers**
   - Click **Add Server**
   - Enter your Usenet provider details:
     - Host
     - Port (usually 563 for SSL)
     - Username
     - Password
     - Connections (check your provider's limit)
     - Enable SSL
   - Save changes

4. **Test Connection**
   - Download a test NZB to verify it works

### Critical Settings

```
MainDir = /downloads
DestDir = /downloads/completed
InterDir = /downloads/intermediate
Categories: Keep default (Movies, TV)
```

**✅ NZBGet Ready**

---

## 2. Prowlarr - Indexer Manager

**Access**: `http://YOUR_SERVER_IP:9696`

### Initial Setup

1. **Authentication** (Recommended)
   - Go to **Settings** → **General**
   - Under **Security**:
     - Authentication Method: `Forms (Login Page)`
     - Username: Choose a username
     - Password: Choose a strong password
   - **Save Changes**

2. **Add Indexers**
   - Go to **Indexers** → **Add Indexer**
   - Search for your indexers (e.g., NZBGeek, NZBFinder, DrunkenSlug)
   - For each indexer:
     - Enter API key or credentials
     - Test and Save

3. **Add Download Client (NZBGet)**
   - Go to **Settings** → **Download Clients**
   - Click **+** to add
   - Select **NZBGet**
   - Configure:
     - Name: `NZBGet`
     - Host: `nzbget` (container name)
     - Port: `6789`
     - Username: `nzbget`
     - Password: Your NZBGet password
     - Test and Save

4. **Add Applications**
   
   **Add Radarr**:
   - Go to **Settings** → **Apps** → **+**
   - Select **Radarr**
   - Sync Level: `Full Sync`
   - Prowlarr Server: `http://localhost:9696`
   - Radarr Server: `http://radarr:7878`
   - API Key: Get from Radarr (see next section)
   - Test and Save

   **Add Sonarr**:
   - Go to **Settings** → **Apps** → **+**
   - Select **Sonarr**
   - Sync Level: `Full Sync`
   - Prowlarr Server: `http://localhost:9696`
   - Sonarr Server: `http://sonarr:8989`
   - API Key: Get from Sonarr (see next section)
   - Test and Save

> **Note**: You'll get API keys from Radarr/Sonarr in next steps. Come back here after configuring them.

**✅ Prowlarr Ready** (Complete app sync after Radarr/Sonarr setup)

---

## 3. Radarr - Movie Manager

**Access**: `http://YOUR_SERVER_IP:7878`

### Initial Setup

1. **Authentication** (Recommended)
   - Go to **Settings** → **General**
   - Under **Security**:
     - Authentication Method: `Forms (Login Page)`
     - Username: Choose a username
     - Password: Choose a strong password
   - **Save Changes**

2. **Get API Key**
   - Go to **Settings** → **General** → **Security**
   - Copy the **API Key**
   - Keep this - you'll need it for Prowlarr and Overseerr

3. **Add Root Folder**
   - Go to **Settings** → **Media Management**
   - Under **Root Folders**, click **Add Root Folder**
   - Enter: `/data/media/movies`
   - Click **OK**

4. **Configure Download Client**
   - Go to **Settings** → **Download Clients**
   - Click **+** to add
   - Select **NZBGet**
   - Configure:
     - Name: `NZBGet`
     - Enable: ✅
     - Host: `nzbget`
     - Port: `6789`
     - Username: `nzbget`
     - Password: Your NZBGet password
     - Category: `Movies`
   - Test and Save

5. **Configure File Management**
   - Go to **Settings** → **Media Management**
   - Enable:
     - ✅ Rename Movies
     - ✅ Replace Illegal Characters
   - Movie Naming Format: `{Movie Title} ({Release Year}) {Quality Full}`
   - Save Changes

6. **Back to Prowlarr**
   - Return to Prowlarr
   - Go to **Settings** → **Apps**
   - Edit or Add Radarr application
   - Enter the API key from step 2
   - Sync indexers

### Testing

- Go to **Movies** → **Add Movies**
- Search for a movie
- It should find results (if indexers configured)

**✅ Radarr Ready**

---

## 4. Sonarr - TV Show Manager

**Access**: `http://YOUR_SERVER_IP:8989`

### Initial Setup

Same as Radarr, but different paths and categories:

1. **Authentication**
   - Go to **Settings** → **General**
   - Set up authentication (username/password)

2. **Get API Key**
   - Go to **Settings** → **General** → **Security**
   - Copy the **API Key**

3. **Add Root Folder**
   - Go to **Settings** → **Media Management**
   - Add Root Folder: `/data/media/tv`

4. **Configure Download Client**
   - Go to **Settings** → **Download Clients**
   - Add **NZBGet**:
     - Host: `nzbget`
     - Port: `6789`
     - Username: `nzbget`
     - Password: Your NZBGet password
     - Category: `TV`
   - Test and Save

5. **Configure File Management**
   - Enable:
     - ✅ Rename Episodes
     - ✅ Replace Illegal Characters
   - Series Folder Format: `{Series Title} ({Series Year})`
   - Season Folder Format: `Season {season:00}`
   - Episode Format: `{Series Title} - S{season:00}E{episode:00} - {Episode Title} {Quality Full}`

6. **Back to Prowlarr**
   - Return to Prowlarr
   - Add/update Sonarr app with API key
   - Sync indexers

**✅ Sonarr Ready**

---

## 5. Plex - Media Server

**Access**: `http://YOUR_SERVER_IP:32400/web`

### Initial Setup

1. **Claim Server**
   - When you first access Plex, it will ask you to sign in
   - Sign in with your Plex account (or create one)
   - Claim the server

2. **Name Your Server**
   - Give it a friendly name (e.g., "Home Media Server")

3. **Add Libraries**

   **Movies Library**:
   - Click **Add Library**
   - Type: `Movies`
   - Name: `Movies`
   - Folder: Click **Browse** → `/data/media/movies`
   - Advanced Settings:
     - Scanner: `Plex Movie Scanner`
     - Agent: `Plex Movie`
   - Add Library

   **TV Shows Library**:
   - Click **Add Library**
   - Type: `TV Shows`
   - Name: `TV Shows`
   - Folder: Click **Browse** → `/data/media/tv`
   - Advanced Settings:
     - Scanner: `Plex Series Scanner`
     - Agent: `Plex Series`
   - Add Library

4. **Configure Remote Access**
   - Go to **Settings** → **Remote Access**
   - Ensure "Manually specify public port" is `32400`
   - Click **Enable Remote Access**
   - Should show: "Fully accessible outside your network" ✅

5. **Optimize Settings** (Optional)
   - Go to **Settings** → **Transcoder**
   - Transcoder quality: `Automatic`
   - Transcoder temporary directory: `/tmp` (default is fine)

**✅ Plex Ready**

---

## 6. Overseerr - Request Manager

**Access**: `http://YOUR_SERVER_IP:5055`

### Initial Setup

1. **Sign In with Plex**
   - Click **Sign in with Plex**
   - Authorize Overseerr to access your Plex account

2. **Configure Plex**
   - Select your Plex server
   - Sync libraries
   - Select which libraries to manage (Movies and TV Shows)

3. **Add Radarr**
   - Go to **Settings** → **Services** → **Radarr**
   - Click **Add Radarr Server**
   - Configure:
     - Server Name: `Radarr`
     - Default Server: ✅
     - 4K Server: ❌ (unless you have a separate 4K Radarr)
     - Hostname/IP: `radarr`
     - Port: `7878`
     - API Key: Your Radarr API key (from step 3 above)
     - Base URL: Leave empty
     - Quality Profile: Select default (e.g., `HD-1080p`)
     - Root Folder: `/data/media/movies`
     - Minimum Availability: `Announced`
   - Test and Save

4. **Add Sonarr**
   - Go to **Settings** → **Services** → **Sonarr**
   - Click **Add Sonarr Server**
   - Configure:
     - Server Name: `Sonarr`
     - Default Server: ✅
     - 4K Server: ❌
     - Hostname/IP: `sonarr`
     - Port: `8989`
     - API Key: Your Sonarr API key
     - Base URL: Leave empty
     - Quality Profile: Select default
     - Root Folder: `/data/media/tv`
     - Language Profile: `English`
     - Season Folders: ✅
   - Test and Save

5. **Configure Notifications** (Optional)
   - Go to **Settings** → **Notifications**
   - Add Email, Discord, Telegram, etc.

6. **Set Permissions**
   - Go to **Settings** → **Users**
   - Configure who can request movies/shows

**✅ Overseerr Ready**

---

## Verification Steps

Now everything should be connected. Test the complete workflow:

### Test Download Workflow

1. **In Overseerr**:
   - Go to **Discover**
   - Find a movie or TV show
   - Click **Request**

2. **Check Radarr/Sonarr**:
   - Open Radarr or Sonarr
   - Go to **Activity** → **Queue**
   - Should see the item searching for releases

3. **Check Prowlarr**:
   - Go to **History**
   - Should see search queries

4. **Check NZBGet**:
   - Go to **Downloads**
   - Should see the download in progress

5. **Wait for Completion**:
   - Once download completes
   - Radarr/Sonarr will import to media folder
   - Plex will auto-scan and add to library

6. **Check Plex**:
   - Refresh your library
   - New content should appear

### Test Remote Access

From a device **outside your network** (mobile data, friend's house):
- Access `http://YOUR_PUBLIC_IP:32400/web` or use Plex app
- Should be able to stream content

---

## Summary: Service Connections

```
User → Overseerr
         ↓
    Radarr/Sonarr
         ↓
      Prowlarr (searches indexers)
         ↓
      NZBGet (downloads)
         ↓
    Radarr/Sonarr (imports to /data/media)
         ↓
      Plex (serves media)
```

---

## Service URLs Quick Reference

| Service    | URL                              | Purpose                |
|------------|----------------------------------|------------------------|
| Prowlarr   | http://YOUR_IP:9696             | Indexer management     |
| Radarr     | http://YOUR_IP:7878             | Movie automation       |
| Sonarr     | http://YOUR_IP:8989             | TV show automation     |
| NZBGet     | http://YOUR_IP:6789             | Usenet downloader      |
| Overseerr  | http://YOUR_IP:5055             | Request interface      |
| Plex       | http://YOUR_IP:32400/web        | Media server           |

---

## Next Steps

✅ All services configured!

Continue with:
- **[VERIFICATION.md](VERIFICATION.md)** - Complete workflow testing
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** - Fix common issues

---

## API Keys Reference

Keep these secure:

```
Radarr API Key: [Get from Settings → General → Security]
Sonarr API Key: [Get from Settings → General → Security]
```

Store these in a password manager!
