#!/bin/bash
# Script to deploy OpenClaw container
# Run this script INSIDE the VM after Docker is installed

set -e

echo "Deploying OpenClaw container..."

# Create directory for OpenClaw
mkdir -p ~/openclaw
cd ~/openclaw

# Copy docker-compose.yml (you'll need to transfer this file to the VM)
# For now, we'll create it directly
cat > docker-compose.yml <<'EOF'
version: '3.8'

services:
  openclaw:
    image: ghcr.io/openclaw/openclaw:latest
    container_name: openclaw
    restart: unless-stopped
    ports:
      - "8080:8080"
    volumes:
      - openclaw-data:/data
    environment:
      - OPENCLAW_PORT=8080
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G

volumes:
  openclaw-data:
    driver: local
EOF

echo "Starting OpenClaw with Docker Compose..."
docker compose up -d

echo ""
echo "OpenClaw deployment complete!"
echo ""
echo "OpenClaw is running at: http://localhost:8080"
echo ""
echo "Useful commands:"
echo "  docker compose ps              # View running containers"
echo "  docker compose logs -f         # View logs"
echo "  docker compose stop            # Stop containers"
echo "  docker compose start           # Start containers"
echo "  docker compose down            # Stop and remove containers"
echo "  docker compose down -v         # Stop, remove containers and volumes"
