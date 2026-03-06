# Section 04 - App Setup and Docker on Web Server

> Goal: Install Docker on the web server, pull your Flask app image from DockerHub, and run it as a container while passing database credentials via environment variables.

---

## Why Docker Here?

Instead of installing Python, pip, and dependencies directly on the server, package everything into a Docker container.

Benefits:
- App runs consistently in CI, locally, and on the server
- Updating the app is pulling a new image
- Rollback is running an older image

---

## Step 1 - Install Docker on Web Server

SSH into web server:

```bash
ssh -i ~/Downloads/lamp-key.pem ubuntu@<WEB_SERVER_PUBLIC_IP>
```

Install Docker:

```bash
sudo apt update
sudo apt install -y docker.io

sudo systemctl start docker
sudo systemctl enable docker

sudo usermod -aG docker ubuntu
newgrp docker

docker --version
```

---

## Step 2 - Pull and Run Your App

For this step, run the container manually to validate deployment.

```bash
# Pull image from DockerHub
sudo docker pull yourdockerhubusername/lamp-demo:latest

# Run app container
sudo docker run -d \
  --name lamp-app \
  --restart unless-stopped \
  -p 5000:5000 \
  -e DB_HOST=<DB_SERVER_PRIVATE_IP> \
  -e DB_PORT=3306 \
  -e DB_NAME=lampdb \
  -e DB_USER=lampuser \
  -e DB_PASSWORD=yourpassword \
  -e FLASK_ENV=production \
  yourdockerhubusername/lamp-demo:latest
```

If the image is not on DockerHub yet, build on server:

```bash
git clone <your-repo-url>
cd <your-repo-folder>
docker login
docker build -t yourdockerhubusername/lamp-demo:latest .
```

---

## Step 3 - Verify the Container Is Running

```bash
sudo docker ps
```

Health check:

```bash
curl http://localhost:5000/health
```

Expected:
- API responds successfully
- Database field shows connected status

---

## Step 4 - Useful Docker Commands (Reference)

```bash
sudo docker ps
sudo docker ps -a
sudo docker logs lamp-app
sudo docker logs -f lamp-app
sudo docker stop lamp-app
sudo docker start lamp-app
sudo docker rm lamp-app
sudo docker images
```

---

## Step 5 - Understand Environment Variable Flow

Credentials flow without hardcoding:

```text
GitHub Secrets
   -> GitHub Actions
   -> docker run -e DB_PASSWORD=...
   -> Container environment
   -> os.environ.get("DB_PASSWORD") in app
   -> MySQL on private subnet
```

---

## Checks and Troubleshooting

```bash
# Container running
sudo docker ps | grep lamp-app

# App reachable
curl http://localhost:5000/health
curl http://localhost:5000/

# DB connectivity test from web server
mysql -h <db_ip> -u lampuser -p
curl -v telnet://<db_ip>:3306
```

---

App is running in Docker. Move on to **Section 05 - NGINX Setup**.
