#!/bin/bash
set -e

echo "=== Catching up to end of Session 2 / start of Session 3 ==="

# 1. Install system packages (safe to re-run if already installed)
sudo apt update
sudo apt install -y postgresql postgresql-contrib python3-pip python3-full python3-venv curl

# 1b. Ensure PostgreSQL service is running, and create user/database if missing
sudo systemctl start postgresql
sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname='myuser'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE USER myuser WITH PASSWORD 'mypassword';"
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname='mydb'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE DATABASE mydb OWNER myuser;"

# 2. Locate seed_session2.sql (same folder, ../Session 2/, or download directly from GitHub)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEED_FILE=""

if [ -f "$SCRIPT_DIR/seed_session2.sql" ]; then
    SEED_FILE="$SCRIPT_DIR/seed_session2.sql"
elif [ -f "$SCRIPT_DIR/../Session 2/seed_session2.sql" ]; then
    SEED_FILE="$SCRIPT_DIR/../Session 2/seed_session2.sql"
else
    echo "seed_session2.sql not found locally; downloading from GitHub..."
    curl -fsSL "https://raw.githubusercontent.com/nHoblet/Cyberjacks_January_Project/main/Session%202/seed_session2.sql" -o /tmp/seed_session2.sql
    SEED_FILE="/tmp/seed_session2.sql"
fi

echo "Loading database from: $SEED_FILE"
psql -U myuser -d mydb -h 127.0.0.1 -f "$SEED_FILE"

# 3. Set up virtual environment & Python packages
mkdir -p ~/sqlapi && cd ~/sqlapi
if [ ! -d ".venv" ]; then
    python3 -m venv .venv
fi
source .venv/bin/activate
pip install fastapi uvicorn "psycopg[binary]"

# 4. Ensure port 8000 is open
sudo ufw allow 8000/tcp

echo "=== Done! Run 'uvicorn main:app --host 0.0.0.0 --port 8000 --reload' to start. ==="
