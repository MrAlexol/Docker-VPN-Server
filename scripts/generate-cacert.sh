#!/bin/bash
set -e

# =========================
# Load .env
# =========================
if [ ! -f .env ]; then
  echo ".env file not found"
  exit 1
fi

export $(grep -v '^#' .env | xargs)

# =========================
# Validation
# =========================
: "${CA_DN:?CA_DN is not set}"
: "${CA_CERT_LIFETIME_DAYS:?CA_CERT_LIFETIME_DAYS is not set}"
: "${CA_KEY_PATH:?CA_KEY_PATH is not set}"
: "${CA_CERT_PATH:?CA_CERT_PATH is not set}"

# =========================
# Safety check
# =========================
if [ -f "$CA_KEY_PATH" ] || [ -f "$CA_CERT_PATH" ]; then
  echo "CA key or certificate already exists"
  echo "  - $CA_KEY_PATH"
  echo "  - $CA_CERT_PATH"
  echo "Refusing to overwrite"
  exit 1
fi

# =========================
# Prepare directories
# =========================
mkdir -p "$(dirname "$CA_KEY_PATH")"
mkdir -p "$(dirname "$CA_CERT_PATH")"

# =========================
# Generate CA private key
# =========================
echo "[*] Generating CA private key"
pki --gen --type rsa --size 4096 --outform pem > "$CA_KEY_PATH"
chmod 600 "$CA_KEY_PATH"

# =========================
# Generate CA certificate
# =========================
echo "[*] Generating CA certificate"

pki --self --ca \
    --lifetime "$CA_CERT_LIFETIME_DAYS" \
    --in "$CA_KEY_PATH" \
    --type rsa \
    --dn "$CA_DN" \
    --outform pem > "$CA_CERT_PATH"

chmod 644 "$CA_CERT_PATH"

echo "[✓] CA certificate generated:"
echo "    - Key : $CA_KEY_PATH"
echo "    - Cert: $CA_CERT_PATH"
