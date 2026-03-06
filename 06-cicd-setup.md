# Section 06 - CI/CD with GitHub Actions

> Goal: Set up a GitHub Actions pipeline so every push to `main` automatically tests the app, builds a Docker image, pushes it to DockerHub, and deploys it to your web server.

---

## What Is CI/CD?

| Term | What it means | Real world analogy |
|---|---|---|
| CI (Continuous Integration) | Automatically test code on every push | Factory quality check before shipping |
| CD (Continuous Deployment) | Automatically deploy if tests pass | Conveyor belt sends product to warehouse |

Without CI/CD: write code -> manual tests -> manual SSH -> manual redeploy.

With CI/CD: write code -> push to GitHub -> everything else is automated.

---

## Step 1 - Add GitHub Secrets

Go to:
- GitHub repo -> **Settings -> Secrets and variables -> Actions -> New repository secret**

Add these secrets:

| Secret Name | Value |
|---|---|
| `DOCKERHUB_USERNAME` | Your DockerHub username |
| `DOCKERHUB_TOKEN` | DockerHub access token |
| `EC2_SSH_KEY` | Full contents of `lamp-key.pem` |
| `WEB_SERVER_IP` | Public IP of web server EC2 |
| `DB_HOST` | Private IP of DB server EC2 |
| `DB_NAME` | `lampdb` |
| `DB_USER` | `lampuser` |
| `DB_PASSWORD` | MySQL password from Section 03 |

Add repository variable (not secret):
- **Variables tab -> New repository variable**
- Name: `EC2_USER`
- Value: `ubuntu`

DockerHub token path:
- DockerHub -> Account Settings -> Security -> New Access Token

---

## Step 2 - Get Your SSH Key Content

`EC2_SSH_KEY` must contain the full PEM key content.

```bash
cat ~/Downloads/lamp-key.pem
```

Copy everything including:

```text
-----BEGIN RSA PRIVATE KEY-----
...
-----END RSA PRIVATE KEY-----
```

Paste into GitHub secret `EC2_SSH_KEY`.

---

## Step 3 - Add the Workflow File to Your Repo

Expected repo structure:

```text
your-repo/
|-- app.py
|-- Dockerfile
|-- requirements.txt
|-- .env.example
`-- .github/
    `-- workflows/
        `-- deploy.yml
```

Commit and push:

```bash
git add .github/workflows/deploy.yml
git commit -m "Add CI/CD pipeline"
git push origin main
```

---

## Step 4 - Watch the Pipeline Run

1. Open GitHub repo -> **Actions** tab
2. Open triggered workflow run
3. Monitor jobs in order:

```text
test -> build -> deploy
```

If `test` fails, `build` and `deploy` will not run.

---

## Step 5 - Understand Each Job

### Job 1: test

```text
- Install Python
- Install dependencies
- Run tests for app routes
- If failed: pipeline stops
```

### Job 2: build

```text
- Login to DockerHub with secrets
- Build Docker image
- Push image: yourusername/lamp-demo:latest
```

### Job 3: deploy

```text
- Setup SSH using EC2_SSH_KEY
- SSH to web server
- Pull latest image
- Stop/remove old container
- Run new container with DB env vars
- Wait and verify /health endpoint
```

---

## Step 6 - Trigger a Deployment

Make a small app change and push:

```bash
git add app.py
git commit -m "Test CI/CD pipeline deployment"
git push origin main
```

Expected: changes go live in 2-3 minutes at:

```text
http://<WEB_SERVER_PUBLIC_IP>
```

---

## Step 7 - Pipeline Overview

```text
Git push to main
   -> JOB: test
   -> JOB: build
   -> JOB: deploy
   -> Health check
```

---

## Common Issues

Pipeline fails at SSH key setup:
- `EC2_SSH_KEY` likely missing full key contents or header/footer lines.

Deploy fails with connection refused:
- Check SSH access to EC2 on port 22.
- For demo, temporarily allow SSH from `0.0.0.0/0` in `lamp-web-sg`, then restrict later.

Health check fails:
- App container may be up but unhealthy.
- Check on web server: `sudo docker logs lamp-app`.

---

CI/CD is live. Move on to **Section 07 - Testing Everything**.
