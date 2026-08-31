#!/usr/bin/env bash
# Idempotent bootstrap for the Albalad Market monorepo (Flask backend + Next.js frontend).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Ensuring python venv support is available"
if ! python3 -c "import ensurepip" >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq python3-venv
fi

echo "==> Setting up backend (Flask)"
cd "$ROOT_DIR/backend"
if [ ! -d venv ]; then
  python3 -m venv venv
fi
source venv/bin/activate
pip install --upgrade pip -q
pip install -q -r requirements.txt

echo "==> Initializing database schema from models and seeding data"
python - <<'PY'
from app import create_app
from app.extensions import db
app = create_app()
with app.app_context():
    db.create_all()
PY
python -m seed
deactivate

echo "==> Installing frontend dependencies (npm workspaces)"
cd "$ROOT_DIR"
npm install

echo "==> Install complete"
