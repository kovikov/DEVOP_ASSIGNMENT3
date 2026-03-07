import os
import socket
from flask import Flask, jsonify

try:
    import mysql.connector
except Exception:
    mysql = None


app = Flask(__name__)


def get_host_ip() -> str:
    try:
        return socket.gethostbyname(socket.gethostname())
    except Exception:
        return "unknown"


def mysql_status() -> str:
    db_host = os.environ.get("DB_HOST")
    db_port = int(os.environ.get("DB_PORT", "3306"))
    db_name = os.environ.get("DB_NAME")
    db_user = os.environ.get("DB_USER")
    db_password = os.environ.get("DB_PASSWORD")

    if not all([db_host, db_name, db_user, db_password]):
        return "Not configured (missing DB env vars)"

    if mysql is None:
        return "Dependency missing (mysql-connector-python not installed)"

    try:
        conn = mysql.connector.connect(
            host=db_host,
            port=db_port,
            user=db_user,
            password=db_password,
            database=db_name,
            connection_timeout=5,
        )
        cursor = conn.cursor()
        cursor.execute("SELECT VERSION()")
        version = cursor.fetchone()[0]
        cursor.close()
        conn.close()
        return f"Connected - MySQL {version}"
    except Exception as exc:
        return f"Unreachable ({exc})"


@app.get("/")
def index():
    hostname = socket.gethostname()
    host_ip = get_host_ip()
    db = mysql_status()

    html = f"""
    <html>
      <head><title>LAMP Stack Demo App</title></head>
      <body style='font-family: Arial, sans-serif; max-width: 760px; margin: 2rem auto;'>
        <h1>LAMP Stack Demo App</h1>
        <p><strong>Server Hostname:</strong> {hostname}</p>
        <p><strong>Server IP:</strong> {host_ip}</p>
        <p><strong>App Status:</strong> Server is running</p>
        <p><strong>Database:</strong> {db}</p>
      </body>
    </html>
    """
    return html


@app.get("/health")
def health():
    return jsonify(
        {
            "status": "healthy",
            "hostname": socket.gethostname(),
            "ip": get_host_ip(),
            "database": mysql_status(),
        }
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
