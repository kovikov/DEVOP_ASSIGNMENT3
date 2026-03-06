# Section 03 - MySQL Setup (Private Subnet)

> Goal: Install MySQL on the database server, create a database and user for our app, and verify that the web server can connect to it.

---

## Why Is the Database on a Private Subnet?

Databases contain your most sensitive data. Putting it on a private subnet means:
- The internet cannot reach it directly
- Only servers inside your VPC (like your web server) can connect
- Even if someone finds the IP, they cannot reach port 3306 from outside

This is standard practice in real-world production systems.

---

## Step 1 - SSH Into the Database Server

Remember: you cannot SSH directly to the DB server. Go through the web server:

```bash
# On your local machine: SSH into web server
ssh -i ~/Downloads/lamp-key.pem ubuntu@<WEB_SERVER_PUBLIC_IP>

# On the web server: SSH into DB server
ssh -i ~/.ssh/lamp-key.pem ubuntu@<DB_SERVER_PRIVATE_IP>
```

You should now be on the DB server. Confirm with:

```bash
hostname
# e.g. ip-10-0-2-45
```

---

## Step 2 - Install MySQL Server

```bash
# Update package list
sudo apt update

# Install MySQL server
sudo apt install -y mysql-server

# Check MySQL is running
sudo systemctl status mysql
```

You should see `active (running)`.

If it is not running, start it:

```bash
sudo systemctl start mysql
sudo systemctl enable mysql
```

---

## Step 3 - Secure MySQL

Run the MySQL security script:

```bash
sudo mysql_secure_installation
```

Answer prompts:
- Validate password component? -> `N` (for this lab)
- Remove anonymous users? -> `Y`
- Disallow root login remotely? -> `Y`
- Remove test database? -> `Y`
- Reload privilege tables? -> `Y`

---

## Step 4 - Create Database and App User

Log into MySQL:

```bash
sudo mysql
```

Run:

```sql
CREATE DATABASE lampdb;

CREATE USER 'lampuser'@'10.0.1.%' IDENTIFIED BY 'yourpassword';

GRANT ALL PRIVILEGES ON lampdb.* TO 'lampuser'@'10.0.1.%';

FLUSH PRIVILEGES;

SHOW DATABASES;

EXIT;
```

Notes:
- Replace `yourpassword` with a strong password.
- `10.0.1.%` restricts access to instances in the web subnet range.
- Ensure this subnet range matches your actual web subnet.

---

## Step 5 - Configure MySQL to Listen for Remote Connections

Edit config:

```bash
sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
```

Find:

```text
bind-address = 127.0.0.1
```

Change to:

```text
bind-address = 0.0.0.0
```

Save and exit: `Ctrl+X` -> `Y` -> `Enter`

Restart MySQL:

```bash
sudo systemctl restart mysql
```

---

## Step 6 - Create a Sample Table (Optional but Recommended)

```bash
sudo mysql
```

```sql
USE lampdb;

CREATE TABLE visitors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    visited_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO visitors () VALUES ();

SELECT * FROM visitors;

EXIT;
```

---

## Step 7 - Test Connection From Web Server

Exit DB server session to return to web server:

```bash
exit
```

Install MySQL client on web server:

```bash
sudo apt update && sudo apt install -y mysql-client
```

Test DB connection:

```bash
mysql -h <DB_SERVER_PRIVATE_IP> -u lampuser -p lampdb
```

If you see `mysql>` prompt, connection is working.

```sql
SHOW TABLES;
EXIT;
```

---

## Checks and Troubleshooting

| Task | Command to Verify |
|---|---|
| MySQL is running on DB server | `sudo systemctl status mysql` |
| Database exists | `SHOW DATABASES;` in mysql shell |
| App user exists | `SELECT user, host FROM mysql.user;` |
| Web server can connect | `mysql -h <DB_PRIVATE_IP> -u lampuser -p lampdb` from web server |
| Login to DB as root (local) | `sudo mysql` |

If needed, drop and recreate user on DB server:

```sql
DROP USER 'lampuser'@'localhost';
CREATE USER 'lampuser'@'10.0.1.%' IDENTIFIED BY 'yourpassword';
GRANT ALL PRIVILEGES ON lampdb.* TO 'lampuser'@'10.0.1.%';
FLUSH PRIVILEGES;
EXIT;
```

---

Database ready. Move on to **Section 04 - App Setup**.
