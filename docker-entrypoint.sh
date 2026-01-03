#!/bin/bash
set -e

export VPN_SERVER=$(cat /run/secrets/vpn_server)
export VPN_DNS=$(cat /run/secrets/vpn_dns)
export VPN_SUBNET=$(cat /run/secrets/vpn_subnet)
export VPN_USER=$(cat /run/secrets/vpn_user)
export VPN_PASSWORD=$(cat /run/secrets/vpn_password)

envsubst < /config/ipsec.conf.template > /etc/ipsec.conf
envsubst < /config/ipsec.secrets.template > /etc/ipsec.secrets

chmod 600 /etc/ipsec.secrets

exec strongswan start --nofork
