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
: "${VPN_SERVER:?VPN_SERVER is not set}"
: "${CA_CERT_PATH:?CA_CERT_PATH is not set}"
: "${CA_KEY_PATH:?CA_KEY_PATH is not set}"
: "${SERVER_KEY_PATH:?SERVER_KEY_PATH is not set}"
: "${SERVER_CERT_PATH:?SERVER_CERT_PATH is not set}"
: "${SERVER_CERT_LIFETIME_DAYS:?SERVER_CERT_LIFETIME_DAYS is not set}"

# =========================
# Prepare directories
# =========================
mkdir -p "$(dirname "$SERVER_KEY_PATH")"
mkdir -p "$(dirname "$SERVER_CERT_PATH")"

# =========================
# Generate server private key
# =========================
echo "[*] Generating server private key"
pki --gen --type rsa --size 4096 --outform pem > "$SERVER_KEY_PATH"

chmod 600 "$SERVER_KEY_PATH"

# =========================
# Generate server certificate
# =========================
echo "[*] Generating server certificate for CN=$VPN_SERVER"

pki --pub --in "$SERVER_KEY_PATH" --type rsa | \
pki --issue \
    --lifetime "$SERVER_CERT_LIFETIME_DAYS" \
    --cacert "$CA_CERT_PATH" \
    --cakey "$CA_KEY_PATH" \
    --dn "CN=$VPN_SERVER" \
    --san "$VPN_SERVER" \
    --flag serverAuth \
    --flag ikeIntermediate \
    --outform pem > "$SERVER_CERT_PATH"

chmod 644 "$SERVER_CERT_PATH"

echo "[✓] Server certificate generated:"
echo "    - Key : $SERVER_KEY_PATH"
echo "    - Cert: $SERVER_CERT_PATH"
