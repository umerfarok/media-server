#!/bin/bash

################################################################################
# Media Stack Management Script
# Quick commands for managing the media stack
################################################################################

STACK_DIR="/opt/media-stack"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

show_usage() {
    echo "Media Stack Management Script"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  start      - Start all services"
    echo "  stop       - Stop all services"
    echo "  restart    - Restart all services"
    echo "  status     - Show container status"
    echo "  logs       - Show logs from all containers"
    echo "  logs [app] - Show logs from specific app"
    echo "  update     - Pull latest images and restart"
    echo "  backup     - Backup configuration"
    echo "  clean      - Remove stopped containers and unused images"
    echo ""
}

cd "$STACK_DIR" || { echo "Error: Cannot access $STACK_DIR"; exit 1; }

case "${1:-help}" in
    start)
        echo -e "${BLUE}Starting media stack...${NC}"
        docker compose up -d
        echo -e "${GREEN}✓ Stack started${NC}"
        ;;
    
    stop)
        echo -e "${YELLOW}Stopping media stack...${NC}"
        docker compose down
        echo -e "${GREEN}✓ Stack stopped${NC}"
        ;;
    
    restart)
        echo -e "${YELLOW}Restarting media stack...${NC}"
        docker compose restart
        echo -e "${GREEN}✓ Stack restarted${NC}"
        ;;
    
    status)
        docker compose ps
        ;;
    
    logs)
        if [ -n "$2" ]; then
            docker compose logs -f "$2"
        else
            docker compose logs -f
        fi
        ;;
    
    update)
        echo -e "${BLUE}Pulling latest images...${NC}"
        docker compose pull
        echo -e "${YELLOW}Restarting services...${NC}"
        docker compose up -d
        echo -e "${GREEN}✓ Update complete${NC}"
        ;;
    
    backup)
        BACKUP_DIR="$HOME/media-stack-backup-$(date +%Y%m%d-%H%M%S)"
        echo -e "${BLUE}Creating backup at $BACKUP_DIR${NC}"
        mkdir -p "$BACKUP_DIR"
        cp -r "$STACK_DIR/config" "$BACKUP_DIR/"
        cp "$STACK_DIR/.env" "$BACKUP_DIR/" 2>/dev/null || true
        cp "$STACK_DIR/docker-compose.yml" "$BACKUP_DIR/"
        echo -e "${GREEN}✓ Backup complete${NC}"
        echo "Backup location: $BACKUP_DIR"
        ;;
    
    clean)
        echo -e "${YELLOW}Cleaning up Docker resources...${NC}"
        docker compose down --remove-orphans
        docker system prune -f
        echo -e "${GREEN}✓ Cleanup complete${NC}"
        ;;
    
    help|--help|-h)
        show_usage
        ;;
    
    *)
        echo "Unknown command: $1"
        echo ""
        show_usage
        exit 1
        ;;
esac
