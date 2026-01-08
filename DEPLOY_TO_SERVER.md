# Quick Guide: Deploy to Your Server

This is a condensed guide for deploying your Dockerized DigiCard Enterprise application to a server.

## Prerequisites
- A Linux server with SSH access
- Your server's IP address or domain name
- Git repository (GitHub, GitLab, etc.) or ability to transfer files via SCP

---

## Method 1: Using Git (Recommended)

### Step 1: Push your code to a Git repository

```bash
# On your local machine (in the DigiCard-Enterprise directory)

# Initialize git if not already done
git init
git add .
git commit -m "Initial commit with Docker setup"

# Add your remote repository
git remote add origin <your-repository-url>
git push -u origin main
```

### Step 2: Deploy on Server

```bash
# SSH into your server
ssh user@your-server-ip

# Clone the repository
git clone <your-repository-url>
cd DigiCard-Enterprise

# Make deployment script executable
chmod +x deploy.sh

# Run setup (installs Docker if needed)
./deploy.sh setup

# Configure your environment
cp .env.example .env
nano .env
# Fill in all the required values (see .env.example for details)

# Start the application
./deploy.sh start

# Check if everything is running
./deploy.sh status
./deploy.sh logs
```

---

## Method 2: Using SCP (Direct File Transfer)

### Step 1: Transfer files to server

```bash
# On your local machine (from parent directory of DigiCard-Enterprise)

# Transfer all files except git and env
rsync -avz --progress \
  --exclude '.git' \
  --exclude '.env' \
  --exclude '__pycache__' \
  --exclude 'node_modules' \
  --exclude '*.pyc' \
  DigiCard-Enterprise/ user@your-server-ip:/home/user/DigiCard-Enterprise/

# Alternative: Using SCP
scp -r DigiCard-Enterprise/ user@your-server-ip:/home/user/
```

### Step 2: Setup on Server

```bash
# SSH into your server
ssh user@your-server-ip

# Navigate to the directory
cd /home/user/DigiCard-Enterprise

# Make deployment script executable
chmod +x deploy.sh

# Run setup
./deploy.sh setup

# Configure environment
cp .env.example .env
nano .env
# Fill in all required values

# Start the application
./deploy.sh start
```

---

## Method 3: Using Docker Hub (Push Pre-built Image)

### Step 1: Build and Push Image

```bash
# On your local machine

# Login to Docker Hub
docker login

# Build the image
docker build -t yourusername/digicard-enterprise:latest .

# Push to Docker Hub
docker push yourusername/digicard-enterprise:latest
```

### Step 2: Update docker-compose.yml on Server

Create a simplified `docker-compose.yml` on your server:

```yaml
version: '3.8'

services:
  db:
    image: postgres:15
    container_name: digicard_db
    restart: unless-stopped
    environment:
      POSTGRES_USER: ${POSTGRES_USER:-admin}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-securepassword}
      POSTGRES_DB: ${POSTGRES_DB:-scanner_prod}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - digicard_network

  backend:
    image: yourusername/digicard-enterprise:latest
    container_name: digicard_backend
    restart: unless-stopped
    ports:
      - "8000:8000"
    env_file:
      - .env
    environment:
      DATABASE_URL: postgresql://${POSTGRES_USER:-admin}:${POSTGRES_PASSWORD:-securepassword}@db:5432/${POSTGRES_DB:-scanner_prod}
    depends_on:
      - db
    networks:
      - digicard_network

networks:
  digicard_network:
    driver: bridge

volumes:
  postgres_data:
```

### Step 3: Deploy

```bash
# On your server
mkdir -p DigiCard-Enterprise
cd DigiCard-Enterprise

# Copy the docker-compose.yml (created above)
nano docker-compose.yml

# Create .env file
nano .env
# Fill in all required values

# Start services
docker-compose up -d

# Check status
docker-compose ps
docker-compose logs -f
```

---

## Essential Configuration

Make sure to configure these in your `.env` file:

```bash
# MUST CHANGE THESE
SECRET_KEY=<generate-with-openssl-rand-hex-32>
POSTGRES_PASSWORD=<strong-database-password>

GOOGLE_CLIENT_ID=<from-google-cloud-console>
GOOGLE_CLIENT_SECRET=<from-google-cloud-console>

MISTRAL_API_KEY=<from-mistral-console>
GROQ_API_KEY=<from-groq-console>

# Update these for your domain
FRONTEND_URL=https://your-domain.com
BACKEND_URL=https://your-domain.com
REDIRECT_URI=https://your-domain.com/api/auth/google/callback
ALLOWED_ORIGINS=https://your-domain.com

# Email settings
SMTP_USER=your-email@your-domain.com
SMTP_PASSWORD=<your-email-password>
```

---

## Verify Deployment

```bash
# Check if services are running
./deploy.sh status
# OR
docker-compose ps

# Check health endpoint
curl http://localhost:8000/health

# View logs
./deploy.sh logs
# OR
docker-compose logs -f
```

---

## Setup Domain and SSL (Production)

### 1. Point your domain to your server
- Add an A record pointing to your server's IP address

### 2. Install Nginx

```bash
sudo apt update
sudo apt install nginx
```

### 3. Configure Nginx

```bash
sudo nano /etc/nginx/sites-available/digicard
```

Paste:

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    client_max_body_size 50M;
}
```

Enable:

```bash
sudo ln -s /etc/nginx/sites-available/digicard /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### 4. Setup SSL with Let's Encrypt

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com -d www.your-domain.com
```

---

## Management Commands

```bash
# Start
./deploy.sh start

# Stop
./deploy.sh stop

# Restart
./deploy.sh restart

# View logs
./deploy.sh logs

# Update (pull latest code and restart)
./deploy.sh update

# Backup database
./deploy.sh backup

# Check status
./deploy.sh status
```

---

## Troubleshooting

### Port already in use
```bash
sudo lsof -i :8000
# Kill the process or change APP_PORT in .env
```

### Database connection issues
```bash
docker logs digicard_db
docker logs digicard_backend
```

### Permission denied
```bash
chmod +x deploy.sh
sudo usermod -aG docker $USER
# Log out and log back in
```

### View detailed logs
```bash
docker-compose logs -f backend
docker-compose logs -f db
```

---

## Quick Reference

| Task | Command |
|------|---------|
| Start everything | `./deploy.sh start` |
| Stop everything | `./deploy.sh stop` |
| View logs | `./deploy.sh logs` |
| Check status | `./deploy.sh status` |
| Backup DB | `./deploy.sh backup` |
| Update app | `./deploy.sh update` |
| Access backend shell | `docker exec -it digicard_backend bash` |
| Access database | `docker exec -it digicard_db psql -U admin -d scanner_prod` |

---

## Success!

Your application should now be running at:
- Local: `http://your-server-ip:8000`
- With domain: `https://your-domain.com`

For detailed information, see [DOCKER_DEPLOYMENT.md](./DOCKER_DEPLOYMENT.md)
