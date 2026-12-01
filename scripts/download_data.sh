#!/usr/bin/env bash
# Downloads the two Olist datasets from Kaggle into data/raw/.
# Needs a Kaggle API token at ~/.kaggle/kaggle.json (Kaggle > Settings > API > Create New Token).
set -euo pipefail
cd "$(dirname "$0")/.."

# Prefer the project venv's kaggle CLI; fall back to one on PATH.
if [[ -x .venv/bin/kaggle ]]; then KAGGLE=.venv/bin/kaggle; PY=.venv/bin/python
else KAGGLE=kaggle; PY=python3; fi

# python.org builds of Python ship without CA certs; use certifi's bundle when available.
if CERT=$("$PY" -c "import certifi; print(certifi.where())" 2>/dev/null); then export SSL_CERT_FILE="$CERT"; fi

if [[ ! -f ~/.kaggle/kaggle.json && ! -f ~/.kaggle/access_token && -z "${KAGGLE_API_TOKEN:-}" && -z "${KAGGLE_KEY:-}" ]]; then
  echo "No Kaggle token found. Create one at kaggle.com > Settings > API > Create New Token," >&2
  echo "then move the downloaded kaggle.json to ~/.kaggle/kaggle.json and run: chmod 600 ~/.kaggle/kaggle.json" >&2
  exit 1
fi

mkdir -p data/raw
"$KAGGLE" datasets download -d olistbr/marketing-funnel-olist -p data/raw --unzip
"$KAGGLE" datasets download -d olistbr/brazilian-ecommerce   -p data/raw --unzip
ls -1 data/raw
