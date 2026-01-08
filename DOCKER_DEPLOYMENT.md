# DigiCard Enterprise - Docker Deployment Guide

This guide provides complete instructions for deploying DigiCard Enterprise using Docker on your server.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Detailed Deployment Steps](#detailed-deployment-steps)
- [Configuration](#configuration)
- [Deployment to Production Server](#deployment-to-production-server)
- [Management Commands](#management-commands)
- [Troubleshooting](#troubleshooting)
- [Security Recommendations](#security-recommendations)

---

## Prerequisites

### On Your Local Machine
- Git installed
- Access to your server via SSH

### On Your Server
- Linux server (Ubuntu 20.04+ or similar)
- Minimum 2GB RAM (4GB recommended)
- Minimum 20GB disk space
- Root or sudo access
- Open ports: 80 (HTTP), 443 (HTTPS), 8000 (application)

---

## Quick Start

### On Your Server

```bash
# 1. Clone the repository
git clone <your-repo-url>
cd DigiCard-Enterprise

# 2. Make deployment script executable
chmod +x deploy.sh

# 3. Run initial setup
./deploy.sh setup

# 4. Configure environment variables
nano .env
# (Edit the .env file with your production values)

# 5. Start the application
./deploy.sh start

# 6. View logs
./deploy.sh logs
```

Your application will be running at `http://your-server-ip:8000`

---

## Detailed Deployment Steps

### Step 1: Prepare Your Local Machine

1. **Ensure all code is committed**
   ```bash
   git add .
   git commit -m "Ready for deployment"
   git push origin main
   ```

2. **Verify .env.example is up to date**
   - Make sure `.env.example` contains all required variables
   - **DO NOT** commit your actual `.env` file

### Step 2: Transfer Files to Server

You have two options:

#### Option A: Using Git (Recommended)

```bash
# On your server
git clone <your-repository-url>
cd DigiCard-Enterprise
```

#### Option B: Using SCP/RSYNC

```bash
# From your local machine
rsync -avz --exclude '.git' --exclude '.env' --exclude '__pycache__' \
  ./DigiCard-Enterprise/ user@your-server:/path/to/DigiCard-Enterprise/
```

### Step 3: Setup on Server

```bash
# SSH into your server
ssh user@your-server-ip

# Navigate to application directory
cd /path/to/DigiCard-Enterprise

# Make deploy script executable
chmod +x deploy.sh

# Run setup (installs Docker if needed)
./deploy.sh setup
```

**Note:** If Docker was just installed, you may need to log out and log back in for group permissions to take effect.

### Step 4: Configure Environment Variables

```bash
# Copy example environment file
cp .env.example .env

# Edit with your production values
nano .env
```

**Critical variables to configure:**

```bash
# Environment
ENVIRONMENT=production
FRONTEND_URL=https://your-domain.com
BACKEND_URL=https://your-domain.com
ALLOWED_ORIGINS=https://your-domain.com

# Database (can use defaults or customize)
POSTGRES_USER=admin
POSTGRES_PASSWORD=<strong-password-here>
POSTGRES_DB=scanner_prod

# Security - MUST CHANGE
SECRET_KEY=<generate-a-strong-random-key>

# Google OAuth
GOOGLE_CLIENT_ID=<your-google-client-id>
GOOGLE_CLIENT_SECRET=<your-google-client-secret>
REDIRECT_URI=https://your-domain.com/api/auth/google/callback

# AI/LLM Provider
LLM_MODEL=llama-3.1-8b-instant
GROQ_API_KEY=<your-groq-api-key>
GEMINI_API_KEY=<your-gemini-api-key>

# OCR Provider
OCR_PROVIDER=mistral
MISTRAL_API_KEY=<your-mistral-api-key>

# Email (Hostinger SMTP)
SMTP_USER=your-email@your-domain.com
SMTP_PASSWORD=<your-email-password>
EMAIL_FROM=DigiCard <your-email@your-domain.com>
```

**Generate a strong SECRET_KEY:**
```bash
openssl rand -hex 32
```

### Step 5: Start the Application

```bash
# Build and start all services
./deploy.sh start

# Check if services are running
./deploy.sh status

# View logs to verify everything started correctly
./deploy.sh logs
```

### Step 6: Verify Deployment

```bash
# Check if the application is responding
curl http://localhost:8000/health

# You should see a health check response
```

### Step 7: Setup Reverse Proxy (Production)

For production, you should use Nginx or Caddy as a reverse proxy with SSL.

#### Using Nginx:

```bash
# Install Nginx
sudo apt update
sudo apt install nginx

# Create Nginx configuration
sudo nano /etc/nginx/sites-available/digicard
```

Paste this configuration:

```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;

    # Redirect HTTP to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name your-domain.com www.your-domain.com;

    # SSL configuration (use Certbot for Let's Encrypt certificates)
    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Proxy settings
    location / {
        proxy_pass http://localhost:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Increase timeout for long-running requests
        proxy_read_timeout 300s;
        proxy_connect_timeout 75s;
    }

    # Increase max body size for file uploads
    client_max_body_size 50M;
}
```

Enable the site:

```bash
sudo ln -s /etc/nginx/sites-available/digicard /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

#### Setup SSL with Let's Encrypt:

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com -d www.your-domain.com
```

---

## Configuration

### Environment Variables

All configuration is done through the `.env` file. Key sections:

#### Database Configuration
```bash
POSTGRES_USER=admin
POSTGRES_PASSWORD=securepassword
POSTGRES_DB=scanner_prod
POSTGRES_PORT=5432
```

#### Application Port
```bash
APP_PORT=8000  # Port exposed to host
```

#### Optional: Custom Docker Settings
You can override default database settings by setting these in `.env`:
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `POSTGRES_DB`
- `POSTGRES_PORT`
- `APP_PORT`

---

## Management Commands

The `deploy.sh` script provides convenient commands:

```bash
# Start services
./deploy.sh start

# Stop services
./deploy.sh stop

# Restart services
./deploy.sh restart

# View logs (all services)
./deploy.sh logs

# View logs (specific service)
./deploy.sh logs backend
./deploy.sh logs db

# Check status
./deploy.sh status

# Update application (pull latest code and restart)
./deploy.sh update

# Backup database
./deploy.sh backup

# Clean everything (DESTRUCTIVE - removes all data)
./deploy.sh clean
```

### Manual Docker Commands

If you prefer to use docker-compose directly:

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild and restart
docker-compose up -d --build

# Execute command in container
docker exec -it digicard_backend bash

# Access database
docker exec -it digicard_db psql -U admin -d scanner_prod
```

---

## Troubleshooting

### Service won't start

```bash
# Check logs
./deploy.sh logs

# Check if ports are already in use
sudo netstat -tlnp | grep 8000
sudo netstat -tlnp | grep 5432

# Check Docker status
docker ps -a
```

### Database connection issues

```bash
# Check if database is healthy
docker exec digicard_db pg_isready -U admin

# Check database logs
docker logs digicard_db

# Verify DATABASE_URL in .env matches docker-compose settings
```

### Permission denied errors

```bash
# Make sure deploy script is executable
chmod +x deploy.sh

# Check Docker permissions
sudo usermod -aG docker $USER
# Log out and log back in
```

### Health check failing

```bash
# Check if the application is responding
curl http://localhost:8000/health

# If not, check application logs
docker logs digicard_backend

# Common issues:
# - .env file not configured correctly
# - Database not ready (wait a few seconds)
# - Missing required environment variables
```

### Port already in use

```bash
# Find what's using the port
sudo lsof -i :8000

# Kill the process or change APP_PORT in .env
```

### Out of disk space

```bash
# Check disk usage
df -h

# Clean up Docker
docker system prune -a

# Remove old images
docker image prune -a
```

---

## Security Recommendations

### 1. Environment Variables
- ✅ Never commit `.env` to version control
- ✅ Use strong passwords for database
- ✅ Generate a unique SECRET_KEY
- ✅ Restrict ALLOWED_ORIGINS to your domain

### 2. Firewall
```bash
# Allow only necessary ports
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw enable
```

### 3. Database
- ✅ Database is not exposed externally (only accessible within Docker network)
- ✅ Regular backups: `./deploy.sh backup`

### 4. SSL/TLS
- ✅ Use Let's Encrypt for free SSL certificates
- ✅ Redirect all HTTP to HTTPS
- ✅ Enable HSTS headers

### 5. Updates
```bash
# Regularly update the system
sudo apt update && sudo apt upgrade -y

# Update Docker images
docker-compose pull
docker-compose up -d
```

### 6. Monitoring
- Set up monitoring for:
  - Disk space
  - Memory usage
  - Application logs
  - Database backups

### 7. Access Control
- Use SSH keys instead of passwords
- Disable root login
- Use a non-default SSH port
- Implement fail2ban

---

## Backup and Restore

### Backup

```bash
# Automatic backup with deploy script
./deploy.sh backup

# Manual backup
docker exec digicard_db pg_dump -U admin scanner_prod > backup.sql
gzip backup.sql
```

### Restore

```bash
# Stop the application
./deploy.sh stop

# Restore from backup
gunzip backup.sql.gz
docker exec -i digicard_db psql -U admin -d scanner_prod < backup.sql

# Start the application
./deploy.sh start
```

---

## Scaling and Performance

### Increase Workers

Edit `Dockerfile` and change the number of workers:

```dockerfile
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "8"]
```

Then rebuild:
```bash
./deploy.sh restart
```

### Database Performance

For production, consider:
- Increasing PostgreSQL shared_buffers
- Adding read replicas
- Implementing connection pooling

---

## Support

For issues or questions:
1. Check the logs: `./deploy.sh logs`
2. Review the troubleshooting section above
3. Check the main documentation in `PRODUCTION_DEPLOYMENT.md`

---

## Summary

You now have a fully Dockerized DigiCard Enterprise application that can be deployed to any server with a single command. The entire stack (database + backend + frontend) runs in containers and can be managed easily with the provided deployment script.

**Key files:**
- `Dockerfile` - Defines the application container
- `docker-compose.yml` - Orchestrates all services
- `.dockerignore` - Excludes unnecessary files from the image
- `deploy.sh` - Convenient management script
- `.env` - Configuration (create from `.env.example`)

**Quick commands:**
```bash
./deploy.sh start    # Start everything
./deploy.sh logs     # View logs
./deploy.sh backup   # Backup database
./deploy.sh update   # Update and restart
```
