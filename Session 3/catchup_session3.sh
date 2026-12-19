#!/bin/bash
set -e

echo "=== Catching up to end of Session 2 / start of Session 3 ==="

# 1. Install system packages (safe to re-run if already installed)
sudo apt update
sudo apt install -y postgresql postgresql-contrib python3-pip python3-full python3-venv

# 2. Reset PostgreSQL tables & seed data
psql -U myuser -d mydb -h 127.0.0.1 -f seed_session2.sql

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