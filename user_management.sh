#!/bin/bash

set -euo pipefail

# Define file paths
CSV_FILE="employees.csv"
LOG_FILE="/var/log/user_management.log"
PASSWORD_DIR="/var/secure"
PASSWORD_FILE="${PASSWORD_DIR}/user_passwords.txt"

# Require root privileges for user/group management and writes under /var
if [[ "${EUID}" -ne 0 ]]; then
    echo "This script must be run as root (use sudo)." >&2
    exit 1
fi

# Ensure CSV file exists
if [[ ! -f "${CSV_FILE}" ]]; then
    echo "CSV file not found: ${CSV_FILE}" >&2
    exit 1
fi

# Ensure secure directory and files exist with proper permissions
mkdir -p "${PASSWORD_DIR}"
chmod 700 "${PASSWORD_DIR}"
touch "${PASSWORD_FILE}" "${LOG_FILE}"
chmod 600 "${PASSWORD_FILE}"

# Function to log messages
log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "${LOG_FILE}"
}

# Read CSV and process entries
while IFS=',' read -r fullname username group needs_sudo; do
    # Handle CRLF CSVs and trim simple whitespace
    fullname="${fullname%$'\r'}"
    username="${username%$'\r'}"
    group="${group%$'\r'}"
    needs_sudo="${needs_sudo%$'\r'}"

    # Skip header row and empty lines
    if [[ "${fullname}" == "Fullname" ]] || [[ -z "${username}" ]]; then
        continue
    fi

    # Check and create group if it does not exist
    if ! getent group "${group}" >/dev/null; then
        groupadd "${group}"
        log_action "Group ${group} created."
    fi

    # Check if user exists
    if id "${username}" &>/dev/null; then
        log_action "User ${username} already exists. Skipping."
        continue
    fi

    # Create user with home directory and bash shell
    useradd -m -s /bin/bash -g "${group}" "${username}"
    log_action "User ${username} created and added to group ${group}."

    # Generate and set a random password
    password="$(openssl rand -base64 12)"
    echo "${username}:${password}" | chpasswd
    log_action "Password set for user ${username}."

    # Store password securely
    echo "${username}:${password}" >> "${PASSWORD_FILE}"

    # Grant sudo rights if required
    if [[ "${needs_sudo}" == "true" ]]; then
        usermod -aG sudo "${username}"
        log_action "Sudo access granted for ${username}."
    fi

done < "${CSV_FILE}"

log_action "User creation process completed successfully."
