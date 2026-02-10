#!/bin/bash

################################################################################
# Media Stack Setup Script
# This script prepares the directory structure and environment for deployment
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Media Stack Setup Script${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}Note: Not running as root. Some operations may require sudo.${NC}"
    SUDO="sudo"
else
    SUDO=""
fi

# Define directories
STACK_DIR="/opt/media-stack"
DATA_DIR="/data"

echo -e "${YELLOW}Step 1: Creating stack directory...${NC}"
$SUDO mkdir -p "$STACK_DIR"
$SUDO mkdir -p "$STACK_DIR/config"/{plex,overseerr,radarr,sonarr,prowlarr,nzbget}
echo -e "${GREEN}✓ Stack directory created at $STACK_DIR${NC}"
echo ""

echo -e "${YELLOW}Step 2: Creating data directories...${NC}"
$SUDO mkdir -p "$DATA_DIR"/{downloads,media/{movies,tv}}
echo -e "${GREEN}✓ Data directories created at $DATA_DIR${NC}"
echo ""

echo -e "${YELLOW}Step 3: Setting permissions...${NC}"
# Get current user's UID and GID
CURRENT_UID=$(id -u)
CURRENT_GID=$(id -g)
echo "Current user UID: $CURRENT_UID, GID: $CURRENT_GID"

if [ -n "$SUDO" ]; then
    echo "Setting ownership of $STACK_DIR to $CURRENT_UID:$CURRENT_GID"
    $SUDO chown -R $CURRENT_UID:$CURRENT_GID "$STACK_DIR"
    
    read -p "Do you want to set ownership of $DATA_DIR to $CURRENT_UID:$CURRENT_GID? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        $SUDO chown -R $CURRENT_UID:$CURRENT_GID "$DATA_DIR"
        echo -e "${GREEN}✓ Ownership set for $DATA_DIR${NC}"
    fi
fi
echo -e "${GREEN}✓ Permissions configured${NC}"
echo ""

echo -e "${YELLOW}Step 4: Checking directory structure...${NC}"
echo "Stack directory:"
ls -la "$STACK_DIR" 2>/dev/null || echo "  Unable to list (may need sudo)"
echo ""
echo "Data structure:"
tree -L 2 "$DATA_DIR" 2>/dev/null || ls -laR "$DATA_DIR"
echo ""

echo -e "${YELLOW}Step 5: Verifying disk space...${NC}"
df -h "$STACK_DIR"
df -h "$DATA_DIR"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Next steps:"
echo "1. Copy docker-compose.yml to $STACK_DIR"
echo "2. Create .env file from .env.example"
echo "3. Update PUID/GID in .env to: $CURRENT_UID/$CURRENT_GID"
echo "4. Run: cd $STACK_DIR && docker compose up -d"
echo ""
echo "For detailed instructions, see DEPLOYMENT.md"
