# DigiCard Enterprise - Docker Setup

Your DigiCard Enterprise application is now fully Dockerized and ready to deploy! 🐳

## What's Included

This Docker setup includes:
- ✅ **Backend** (FastAPI application)
- ✅ **Frontend** (Static files served by FastAPI)
- ✅ **Database** (PostgreSQL 15)
- ✅ **Deployment Script** (Easy management commands)
- ✅ **Health Checks** (Automatic monitoring)
- ✅ **Complete Documentation**

## Files Created

```
DigiCard-Enterprise/
├── Dockerfile                  # Backend + Frontend container definition
├── docker-compose.yml          # Multi-service orchestration
├── .dockerignore              # Files to exclude from Docker build
├── deploy.sh                  # Deployment management script
├── DOCKER_DEPLOYMENT.md       # Comprehensive deployment guide
├── DEPLOY_TO_SERVER.md        # Quick deployment guide
└── .env                       # Configuration (create from .env.example)
```

## Quick Start (Local Testing)

```bash
# 1. Create your .env file
cp .env.example .env
# Edit .env with your configuration

# 2. Make deploy script executable
chmod +x deploy.sh

# 3. Start everything
./deploy.sh start

# 4. Check status
./deploy.sh status

# 5. View logs
./deploy.sh logs

# 6. Access the application
open http://localhost:8000
```

## Deploy to Server

### Option 1: Via Git (Recommended)

```bash
# 1. Push to your Git repository
git add .
git commit -m "Docker setup complete"
git push origin main

# 2. On your server
ssh user@your-server
git clone <your-repo-url>
cd DigiCard-Enterprise
chmod +x deploy.sh
./deploy.sh setup
cp .env.example .env
nano .env  # Configure your settings
./deploy.sh start
```

### Option 2: Direct File Transfer

```bash
# From your local machine
rsync -avz --exclude '.git' --exclude '.env' \
  DigiCard-Enterprise/ user@your-server:/path/to/DigiCard-Enterprise/

# On your server
ssh user@your-server
cd /path/to/DigiCard-Enterprise
chmod +x deploy.sh
./deploy.sh setup
cp .env.example .env
nano .env  # Configure your settings
./deploy.sh start
```

## Management Commands

```bash
./deploy.sh start      # Build and start all services
./deploy.sh stop       # Stop all services
./deploy.sh restart    # Restart all services
./deploy.sh logs       # View logs (all services)
./deploy.sh status     # Show service status
./deploy.sh update     # Pull updates and restart
./deploy.sh backup     # Backup database
./deploy.sh clean      # Remove everything (DESTRUCTIVE)
```

## Architecture

```
┌─────────────────────────────────────────┐
│         Docker Compose Network          │
│                                         │
│  ┌──────────────┐    ┌──────────────┐  │
│  │   Backend    │    │  PostgreSQL  │  │
│  │   (FastAPI)  │◄───┤   Database   │  │
│  │              │    │              │  │
│  │   Frontend   │    │              │  │
│  │  (Static)    │    │              │  │
│  └──────┬───────┘    └──────────────┘  │
│         │                               │
└─────────┼───────────────────────────────┘
          │
          ▼
     Port 8000 (Host)
```

## Environment Variables

Critical variables to configure in `.env`:

```bash
# Security
SECRET_KEY=<generate-with-openssl-rand-hex-32>

# URLs
FRONTEND_URL=https://your-domain.com
BACKEND_URL=https://your-domain.com

# Database (auto-configured in Docker)
POSTGRES_USER=admin
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=scanner_prod

# Google OAuth
GOOGLE_CLIENT_ID=<your-client-id>
GOOGLE_CLIENT_SECRET=<your-secret>
REDIRECT_URI=https://your-domain.com/api/auth/google/callback

# API Keys
MISTRAL_API_KEY=<your-key>
GROQ_API_KEY=<your-key>

# Email
SMTP_USER=your-email@your-domain.com
SMTP_PASSWORD=<your-password>
```

## Health Checks

The application includes health check endpoints:

```bash
# Check application health
curl http://localhost:8000/health

# Response
{
  "status": "healthy",
  "service": "digicard-enterprise",
  "timestamp": "2024-01-09T12:00:00.000Z"
}
```

## Production Deployment

For production with SSL:

1. **Setup Domain**: Point your domain to server IP
2. **Install Nginx**: `sudo apt install nginx`
3. **Configure Reverse Proxy**: See `DOCKER_DEPLOYMENT.md`
4. **Setup SSL**: `sudo certbot --nginx -d your-domain.com`
5. **Configure Firewall**: Allow ports 80, 443

## Troubleshooting

### Services won't start
```bash
./deploy.sh logs              # Check logs
docker-compose ps             # Check status
```

### Port conflicts
```bash
sudo lsof -i :8000           # Check what's using port
# Change APP_PORT in .env if needed
```

### Permission issues
```bash
chmod +x deploy.sh
sudo usermod -aG docker $USER  # Add user to docker group
# Log out and back in
```

### Database issues
```bash
docker logs digicard_db
docker exec -it digicard_db psql -U admin -d scanner_prod
```

## Documentation

- **[DOCKER_DEPLOYMENT.md](./DOCKER_DEPLOYMENT.md)** - Comprehensive deployment guide
- **[DEPLOY_TO_SERVER.md](./DEPLOY_TO_SERVER.md)** - Quick deployment reference
- **[PRODUCTION_DEPLOYMENT.md](./PRODUCTION_DEPLOYMENT.md)** - Original production guide
- **[.env.example](./.env.example)** - Configuration template

## Key Features

✅ **Zero Configuration on Server** - Just upload and run
✅ **Self-Contained** - All dependencies included
✅ **Health Monitoring** - Built-in health checks
✅ **Easy Updates** - Single command to update
✅ **Database Backups** - Built-in backup command
✅ **Production Ready** - Optimized for production use
✅ **Secure** - Environment-based configuration

## Next Steps

1. ✅ Test locally with `./deploy.sh start`
2. ✅ Configure your `.env` file
3. ✅ Push to your Git repository
4. ✅ Deploy to your server
5. ✅ Setup Nginx reverse proxy (optional)
6. ✅ Configure SSL with Let's Encrypt (optional)
7. ✅ Setup automated backups

## Support

- Check logs: `./deploy.sh logs`
- View status: `./deploy.sh status`
- Read full documentation: `DOCKER_DEPLOYMENT.md`

---

**Your application is ready to deploy! No configuration needed on the server - just upload and run.** 🚀
