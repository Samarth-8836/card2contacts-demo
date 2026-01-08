#!/bin/bash

# ==============================================================================
# DigiCard Enterprise - Deployment Script
# ==============================================================================
# This script helps you deploy, update, and manage the DigiCard Enterprise
# application on your server.
#
# Usage:
#   ./deploy.sh [command]
#
# Commands:
#   setup       - Initial setup (install Docker, clone repo)
#   start       - Build and start all services
#   stop        - Stop all services
#   restart     - Restart all services
#   logs        - View application logs
#   update      - Pull latest changes and restart
#   backup      - Backup database
#   clean       - Remove all containers and volumes (DESTRUCTIVE)
#   status      - Show status of all services
# ==============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored message
print_message() {
    echo -e "${2}${1}${NC}"
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_message "Docker is not installed!" "$RED"
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_message "Docker Compose is not installed!" "$RED"
        exit 1
    fi
}

# Get docker-compose command (handle both docker-compose and docker compose)
get_compose_cmd() {
    if command -v docker-compose &> /dev/null; then
        echo "docker-compose"
    else
        echo "docker compose"
    fi
}

# Setup command - install Docker and dependencies
cmd_setup() {
    print_message "Starting setup..." "$BLUE"

    # Check if running on Linux
    if [[ "$OSTYPE" != "linux-gnu"* ]]; then
        print_message "This setup script is designed for Linux. Please install Docker manually on other systems." "$YELLOW"
        exit 1
    fi

    # Install Docker if not present
    if ! command -v docker &> /dev/null; then
        print_message "Installing Docker..." "$BLUE"
        curl -fsSL https://get.docker.com -o get-docker.sh
        sudo sh get-docker.sh
        sudo usermod -aG docker $USER
        rm get-docker.sh
        print_message "Docker installed successfully!" "$GREEN"
        print_message "Please log out and log back in for Docker permissions to take effect." "$YELLOW"
    else
        print_message "Docker is already installed." "$GREEN"
    fi

    # Check for .env file
    if [ ! -f .env ]; then
        print_message ".env file not found! Copying from .env.example..." "$YELLOW"
        cp .env.example .env
        print_message "Please edit the .env file with your configuration before starting the application." "$YELLOW"
        exit 1
    fi

    print_message "Setup complete!" "$GREEN"
}

# Start command - build and start services
cmd_start() {
    print_message "Building and starting services..." "$BLUE"
    check_docker

    COMPOSE_CMD=$(get_compose_cmd)

    # Check for .env file
    if [ ! -f .env ]; then
        print_message ".env file not found! Please run './deploy.sh setup' first." "$RED"
        exit 1
    fi

    # Build and start services
    $COMPOSE_CMD up -d --build

    print_message "Services started successfully!" "$GREEN"
    print_message "Backend is available at: http://localhost:8000" "$BLUE"
    print_message "To view logs, run: ./deploy.sh logs" "$BLUE"
}

# Stop command
cmd_stop() {
    print_message "Stopping services..." "$BLUE"
    check_docker

    COMPOSE_CMD=$(get_compose_cmd)
    $COMPOSE_CMD down

    print_message "Services stopped successfully!" "$GREEN"
}

# Restart command
cmd_restart() {
    print_message "Restarting services..." "$BLUE"
    cmd_stop
    cmd_start
}

# Logs command
cmd_logs() {
    check_docker
    COMPOSE_CMD=$(get_compose_cmd)

    if [ -z "$2" ]; then
        $COMPOSE_CMD logs -f
    else
        $COMPOSE_CMD logs -f "$2"
    fi
}

# Update command - pull latest changes and restart
cmd_update() {
    print_message "Updating application..." "$BLUE"
    check_docker

    # Pull latest changes (if in a git repo)
    if [ -d .git ]; then
        print_message "Pulling latest changes from git..." "$BLUE"
        git pull
    fi

    # Restart services with new build
    cmd_restart

    print_message "Update complete!" "$GREEN"
}

# Backup command
cmd_backup() {
    print_message "Backing up database..." "$BLUE"
    check_docker

    BACKUP_DIR="./backups"
    mkdir -p $BACKUP_DIR

    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    BACKUP_FILE="$BACKUP_DIR/db_backup_$TIMESTAMP.sql"

    docker exec digicard_db pg_dump -U admin scanner_prod > "$BACKUP_FILE"

    # Compress the backup
    gzip "$BACKUP_FILE"

    print_message "Database backed up to: ${BACKUP_FILE}.gz" "$GREEN"
}

# Clean command - remove everything
cmd_clean() {
    print_message "WARNING: This will remove all containers, volumes, and data!" "$RED"
    read -p "Are you sure? (yes/no): " -r

    if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
        print_message "Cancelled." "$YELLOW"
        exit 0
    fi

    check_docker
    COMPOSE_CMD=$(get_compose_cmd)

    $COMPOSE_CMD down -v
    docker system prune -af

    print_message "Cleanup complete!" "$GREEN"
}

# Status command
cmd_status() {
    check_docker
    COMPOSE_CMD=$(get_compose_cmd)

    print_message "Service Status:" "$BLUE"
    $COMPOSE_CMD ps
}

# Main command handler
case "${1}" in
    setup)
        cmd_setup
        ;;
    start)
        cmd_start
        ;;
    stop)
        cmd_stop
        ;;
    restart)
        cmd_restart
        ;;
    logs)
        cmd_logs "$@"
        ;;
    update)
        cmd_update
        ;;
    backup)
        cmd_backup
        ;;
    clean)
        cmd_clean
        ;;
    status)
        cmd_status
        ;;
    *)
        print_message "DigiCard Enterprise - Deployment Script" "$BLUE"
        echo ""
        echo "Usage: ./deploy.sh [command]"
        echo ""
        echo "Commands:"
        echo "  setup       - Initial setup (install Docker, clone repo)"
        echo "  start       - Build and start all services"
        echo "  stop        - Stop all services"
        echo "  restart     - Restart all services"
        echo "  logs        - View application logs (add service name for specific service)"
        echo "  update      - Pull latest changes and restart"
        echo "  backup      - Backup database"
        echo "  clean       - Remove all containers and volumes (DESTRUCTIVE)"
        echo "  status      - Show status of all services"
        echo ""
        exit 1
        ;;
esac
