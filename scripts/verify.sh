#!/bin/bash

################################################################################
# Media Stack Verification Script
# Checks if all services are running correctly and accessible
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Media Stack Verification${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Function to check if URL is accessible
check_url() {
    local name=$1
    local url=$2
    local expected_code=${3:-200}
    
    echo -n "Checking $name... "
    
    status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url" 2>/dev/null || echo "000")
    
    if [ "$status_code" = "$expected_code" ] || [ "$status_code" = "302" ] || [ "$status_code" = "301" ]; then
        echo -e "${GREEN}✓ OK${NC} (HTTP $status_code)"
        return 0
    else
        echo -e "${RED}✗ FAILED${NC} (HTTP $status_code)"
        return 1
    fi
}

# Check Docker
echo -e "${YELLOW}Step 1: Checking Docker...${NC}"
if command -v docker &> /dev/null; then
    echo -e "${GREEN}✓ Docker is installed${NC}"
    docker --version
else
    echo -e "${RED}✗ Docker is not installed${NC}"
    exit 1
fi
echo ""

# Check Docker Compose
echo -e "${YELLOW}Step 2: Checking Docker Compose...${NC}"
if docker compose version &> /dev/null; then
    echo -e "${GREEN}✓ Docker Compose is available${NC}"
    docker compose version
else
    echo -e "${RED}✗ Docker Compose is not available${NC}"
    exit 1
fi
echo ""

# Check containers
echo -e "${YELLOW}Step 3: Checking containers...${NC}"
echo "Container Status:"
docker compose ps
echo ""

# Check if containers are running
containers=("prowlarr" "radarr" "sonarr" "nzbget" "overseerr" "plex")
all_running=true

for container in "${containers[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        echo -e "${GREEN}✓${NC} $container is running"
    else
        echo -e "${RED}✗${NC} $container is NOT running"
        all_running=false
    fi
done
echo ""

if [ "$all_running" = false ]; then
    echo -e "${RED}Some containers are not running. Check with: docker compose logs${NC}"
    exit 1
fi

# Check web interfaces
echo -e "${YELLOW}Step 4: Checking web interfaces...${NC}"
check_url "Prowlarr" "http://localhost:9696"
check_url "Radarr" "http://localhost:7878"
check_url "Sonarr" "http://localhost:8989"
check_url "NZBGet" "http://localhost:6789"
check_url "Overseerr" "http://localhost:5055"
check_url "Plex" "http://localhost:32400/web/index.html"
echo ""

# Check volume mounts
echo -e "${YELLOW}Step 5: Verifying volume mounts...${NC}"
echo "Radarr /data mount:"
docker exec radarr ls -la /data 2>/dev/null | head -5

echo ""
echo "Sonarr /data mount:"
docker exec sonarr ls -la /data 2>/dev/null | head -5

echo ""
echo "NZBGet /downloads mount:"
docker exec nzbget ls -la /downloads 2>/dev/null | head -5

echo ""
echo "Plex /data/media mount:"
docker exec plex ls -la /data/media 2>/dev/null | head -5
echo ""

# Check port bindings
echo -e "${YELLOW}Step 6: Checking port bindings...${NC}"
ports=(9696 7878 8989 6789 5055 32400)
for port in "${ports[@]}"; do
    if ss -ltn 2>/dev/null | grep -q ":$port " || netstat -ltn 2>/dev/null | grep -q ":$port "; then
        echo -e "${GREEN}✓${NC} Port $port is listening"
    else
        echo -e "${YELLOW}?${NC} Port $port status unclear (may need root)"
    fi
done
echo ""

# Summary
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Verification Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "Access URLs:"
echo "  Prowlarr:  http://YOUR_SERVER_IP:9696"
echo "  Radarr:    http://YOUR_SERVER_IP:7878"
echo "  Sonarr:    http://YOUR_SERVER_IP:8989"
echo "  NZBGet:    http://YOUR_SERVER_IP:6789"
echo "  Overseerr: http://YOUR_SERVER_IP:5055"
echo "  Plex:      http://YOUR_SERVER_IP:32400/web"
echo ""
echo -e "${GREEN}Verification complete!${NC}"
echo ""
echo "Next: Configure services using CONFIGURATION.md"
