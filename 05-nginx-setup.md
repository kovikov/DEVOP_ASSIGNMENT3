# Section 05 - NGINX Reverse Proxy Setup

> Goal: Install NGINX on the web server and configure it to sit in front of the Flask app so users hit port 80 and NGINX forwards to Flask on port 5000.

---

## What Is a Reverse Proxy?

Without NGINX:

```text
User -> port 80 -> ??? (nothing listening here)
User -> port 5000 -> Flask app (not ideal for users)
```

With NGINX:

```text
User -> port 80 -> NGINX -> port 5000 -> Flask app
```

NGINX acts as the front door for incoming HTTP requests.

Why use it:
- Users access standard HTTP port 80
- Better SSL/TLS handling for HTTPS later
- Better performance for static files
- Standard production deployment pattern

---

## Step 1 - Install NGINX

On your web server:

```bash
sudo apt update
sudo apt install -y nginx

sudo systemctl start nginx
sudo systemctl enable nginx

sudo systemctl status nginx
```

Test in browser:

```text
http://<WEB_SERVER_PUBLIC_IP>
```

You should see the default NGINX welcome page.

---

## Step 2 - Configure NGINX as a Reverse Proxy

Create app config:

```bash
sudo nano /etc/nginx/sites-available/lamp-app
```

Paste:

```nginx
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;

        proxy_connect_timeout 60s;
        proxy_read_timeout 60s;
    }
}
```

Save and exit: `Ctrl+X` -> `Y` -> `Enter`

---

## Step 3 - Enable the Config

```bash
sudo ln -s /etc/nginx/sites-available/lamp-app /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default

sudo nginx -t
sudo systemctl reload nginx
```

Expected from `nginx -t`:
- `syntax is ok`
- `test is successful`

---

## Step 4 - Test the Full Flow

Open:

```text
http://<WEB_SERVER_PUBLIC_IP>
```

If successful, traffic flow is:

```text
Browser
  -> port 80
  -> NGINX on web server
  -> port 5000
  -> Flask (Docker container)
  -> port 3306
  -> MySQL (private subnet DB server)
```

---

## Step 5 - Test the Health Endpoint

```bash
curl http://<WEB_SERVER_PUBLIC_IP>/health
```

Expected JSON includes:
- `status: healthy`
- host identifier
- database connected information

---

## Common Issues

NGINX reload fails (`nginx -t`):
- Check config typos and missing semicolons.

Browser shows NGINX welcome page:
- Default site is still enabled.
- Run `sudo rm /etc/nginx/sites-enabled/default && sudo systemctl reload nginx`.

Browser shows 502 Bad Gateway:
- Flask container may be down.
- Check `sudo docker ps`.

App loads but DB is unreachable:
- Verify `DB_HOST` is DB private IP.
- Verify MySQL is running on DB server.

---

## NGINX Config Reference

```text
/etc/nginx/
|-- nginx.conf
|-- sites-available/
|   `-- lamp-app
`-- sites-enabled/
    `-- lamp-app -> /etc/nginx/sites-available/lamp-app
```

---

NGINX is configured. Move on to **Section 06 - CI/CD Setup**.
