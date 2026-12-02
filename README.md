# Authentik in a homelab

This repo is my personal configuration for using authentik
on my homelab.
Authentik is an IdP and SSO platform, and the
[authentik docs](https://docs.goauthentik.io/) are 
pretty good and can explain a bit more about what that
means.
This authentik instance is currently not internet-facing
and is deployed using the service in the `docker-compose.yml`
file.

This is mostly set up using the default settings, but
port 9300 has been exposed for Prometheus metrics.

## LDAP outpost certificate

Certbot obtains and renews the LDAP outpost certificate using the
Cloudflare DNS-01 challenge. Set `CERTBOT_EMAIL` and
`LDAP_CERT_DOMAIN` in `.env`, then create the Cloudflare credentials
file with a token scoped to DNS editing for this zone:

```sh
cp certbot/cloudflare.ini.template certbot/cloudflare.ini
chmod 600 certbot/cloudflare.ini
```

Replace the placeholder token in `certbot/cloudflare.ini`, then start
Certbot:

```sh
docker compose up -d certbot
docker compose logs -f certbot
```

The certificate is stored under `./certs` and discovered by the
Authentik worker. Certbot checks for renewal every 12 hours. Keep the
Cloudflare credentials file and the certificate directory out of version
control.

## Terraform

Authentik resources (users, groups, applications, and flows) are
managed as code using Terraform. See the
[terraform/README.md](terraform/README.md) for setup instructions
and details on what is managed.
