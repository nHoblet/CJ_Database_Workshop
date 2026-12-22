#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo " Imperium Aeternal - Session 4 Catch-Up"
echo "=========================================="

# 1. Run Session 3 catch-up (PostgreSQL + seed data)
echo "[1/5] Running Session 3 database setup..."
curl -fsSL "https://raw.githubusercontent.com/nHoblet/Cyberjacks_January_Project/main/Session%203/catchup_session3.sh" | bash

# 2. Ensure Python / venv packages and project folder exist
echo "[2/5] Installing Python/venv tools and setting up ~/sqlapi..."
sudo apt update
sudo apt install -y python3-pip python3-full python3-venv curl

mkdir -p ~/sqlapi
cd ~/sqlapi

if [ ! -d ".venv" ]; then
    python3 -m venv .venv
fi

# 3. Install API packages into the virtual environment
echo "[3/5] Installing FastAPI, Uvicorn, psycopg, and python-dotenv..."
source .venv/bin/activate
pip install --upgrade pip
pip install fastapi uvicorn "psycopg[binary]" python-dotenv

# 4. Create .env only if it doesn't already exist
echo "[4/5] Checking .env..."
if [ ! -f ".env" ]; then
    cat <<EOF > .env
DB_NAME=your_database_name
DB_USER=your_database_user
DB_PASSWORD=your_database_password
EOF
    echo "  Created placeholder ~/sqlapi/.env — update it with your DB credentials."
else
    echo "  .env already exists — keeping it."
fi

# 5. Pull starter/finished main.py
echo "[5/5] Downloading main.py..."
curl -fsSL "https://raw.githubusercontent.com/nHoblet/Cyberjacks_January_Project/main/Session%203/main_template.py" -o main.py

# Ensure firewall allows port 8000
echo "Allowing port 8000/tcp through UFW..."
sudo ufw allow 8000/tcp || true

echo ""
echo "=========================================="
echo " Catch-up complete!"
echo "=========================================="
echo "If .env was just created, edit it with: nano ~/sqlapi/.env"
echo "Then start your API server:"
echo "  cd ~/sqlapi && source .venv/bin/activate"
echo "  uvicorn main:app --host 0.0.0.0 --port 8000 --reload"