#!/bin/sh
set -eu

certbot certonly \
  --non-interactive \
  --agree-tos \
  --email "$CERTBOT_EMAIL" \
  --dns-cloudflare \
  --dns-cloudflare-credentials /run/secrets/cloudflare.ini \
  --dns-cloudflare-propagation-seconds 30 \
  --keep-until-expiring \
  --cert-name ldap-outpost \
  -d "$LDAP_CERT_DOMAIN"

while :; do
  sleep 12h
  certbot renew --non-interactive --quiet
done
