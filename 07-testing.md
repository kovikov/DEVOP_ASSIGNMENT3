# Section 07 - Testing and Verification

> Goal: Verify every part of the stack works, from browser down to the database on the private subnet.

---

## The Full Stack Test Checklist

Work through these in order. Each test validates a different layer.

---

### Test 1 - VPC and Subnet Setup

In AWS Console, verify:

- [ ] VPC `lamp-vpc` exists with CIDR `10.0.0.0/16`
- [ ] Public subnet `10.0.1.0/24` has auto-assign public IP enabled
- [ ] Private subnet `10.0.2.0/24` has no public IP assignment
- [ ] Internet Gateway `lamp-igw` is attached to the VPC
- [ ] Public route table has route `0.0.0.0/0 -> lamp-igw`
- [ ] Private route table has no internet route

---

### Test 2 - Security Groups

Verify security groups:

`lamp-web-sg` should allow:

```text
Inbound:  Port 80  from 0.0.0.0/0
Inbound:  Port 443 from 0.0.0.0/0
Inbound:  Port 22  from your IP only
Outbound: All traffic (default)
```

`lamp-db-sg` should allow:

```text
Inbound:  Port 3306 from lamp-web-sg only
Inbound:  Port 22   from your IP only
Outbound: All traffic (default)
```

---

### Test 3 - SSH Access

```bash
# SSH into web server
ssh -i ~/Downloads/lamp-key.pem ubuntu@<WEB_SERVER_PUBLIC_IP>

# From web server, SSH into DB server
ssh -i ~/.ssh/lamp-key.pem ubuntu@<DB_SERVER_PRIVATE_IP>
```

Expected:
- Ubuntu welcome message on both hops.

---

### Test 4 - Database Is Running

On DB server:

```bash
sudo systemctl status mysql

sudo mysql -e "SHOW DATABASES;"

sudo mysql -e "SELECT user, host FROM mysql.user WHERE user='lampuser';"
```

Expected:
- MySQL is `active (running)`
- `lampdb` appears in database list
- `lampuser` host is `10.0.1.%`

---

### Test 5 - Public/Private Subnet Communication

From web server:

```bash
mysql -h <DB_SERVER_PRIVATE_IP> -u lampuser -p lampdb
```

If successful, run:

```sql
SHOW TABLES;
EXIT;
```

Expected:
- `mysql>` prompt appears
- `visitors` table is listed

If this fails, check:
- `lamp-db-sg` allows port 3306 from `lamp-web-sg`
- MySQL `bind-address` is `0.0.0.0`

---

### Test 6 - Docker Container Is Running

On web server:

```bash
sudo docker ps
sudo docker logs lamp-app
curl http://localhost:5000/health
```

Expected:
- `lamp-app` container is `Up`
- Logs show app startup without fatal errors
- `/health` returns healthy with DB connected info

---

### Test 7 - NGINX Is Forwarding Traffic

On web server:

```bash
sudo systemctl status nginx
sudo nginx -t
curl http://localhost/health
```

Expected:
- NGINX is `active (running)`
- Config test is successful
- `localhost/health` returns same healthy response as port 5000

---

### Test 8 - App Is Live in Browser

Open:

```text
http://<WEB_SERVER_PUBLIC_IP>
```

Expected page shows:
- Server hostname
- Server IP
- App status running
- Database connected

---

### Test 9 - CI/CD Pipeline Works

1. Make a small edit in `app.py`
2. Push to GitHub:

```bash
git add app.py
git commit -m "Test deployment via CI/CD"
git push origin main
```

3. Open GitHub Actions and watch workflow
4. Refresh browser after completion

Expected:
- Change appears live without manual server deployment

---

### Test 10 - Private Subnet Security (Prove It)

From local machine (not via web server):

```bash
mysql -h <DB_SERVER_PRIVATE_IP> -u lampuser -p lampdb
```

Expected:
- Connection fails or times out.

Reason:
- DB server has no public IP
- DB SG does not allow internet MySQL access

---

## Full Stack Summary

If all 10 tests pass, architecture is validated end-to-end:

```text
Internet
   -> Port 80
   -> Public subnet (NGINX -> Flask container)
   -> Port 3306 internal only
   -> Private subnet (MySQL)

Deployment path:
GitHub -> GitHub Actions -> DockerHub -> EC2
```

---

## Cleanup (Avoid AWS Charges)

In AWS Console:

```text
1. EC2 -> Instances -> select both -> Terminate
2. VPC -> Your VPCs -> select lamp-vpc -> Delete VPC
```

Note:
- Stopped EC2 instances can still incur EBS charges.
- Terminate resources when project is complete.

---

Congratulations. You have built a production-style LAMP stack on AWS from scratch.
