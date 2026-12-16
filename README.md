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

## Jellyfin LDAP integration

Jellyfin uses the LDAP Authentication plugin to authenticate against the
Authentik LDAP outpost. The authentication is configured to use the MFA
settings, so a user who has MFA enabled should type in their password as
`<password>;<token>`, where `<password>` is the password they would
normally use to log in to Authentik and `<token>` is the current TOTP token.

See the [docs](https://integrations.goauthentik.io/media/jellyfin/).
After deploying, install the LDAP Authentication plugin in Jellyfin,
then open its settings from **Dashboard > Plugins** and use:

| Jellyfin setting | Value |
| --- | --- |
| LDAP Server | `ldap.example.com` (the `tls_server_name` / `LDAP_CERT_DOMAIN` host) |
| LDAP Port | `636` |
| Secure LDAP | Enabled |
| LDAP Bind User | `cn=jellyfin-ldap-ldapservice,ou=users,dc=ldap,dc=example,dc=com` |
| LDAP Bind User Password | Generated service-account password from Terraform output `ldap_service_accounts.jellyfin.password` |
| LDAP Base DN for searches | `dc=ldap,dc=example,dc=com` |
| LDAP Search Filter | `(memberOf=cn=Jellyfin LDAP Users,ou=groups,dc=ldap,dc=example,dc=com)` |
| LDAP Search Attributes | `uid, cn, mail, displayName` |
| LDAP Uid Attribute | `uid` |
| LDAP Username Attribute | `cn` |
| Enable User Creation | Enabled |
| LDAP Admin Filter | `(memberOf=cn=Jellyfin LDAP Admins,ou=groups,dc=ldap,dc=example,dc=com)` |

Retrieve the service accounts password from the terraform state.

## Terraform

Authentik resources (users, groups, applications, and flows) are
managed as code using Terraform. See the
[terraform/README.md](terraform/README.md) for setup instructions
and details on what is managed.

## AWS IAM Identity Center

Authentik is also the identity source for AWS IAM Identity Center (SAML
sign-in, SCIM provisioning). See
[docs/aws-identity-center.md](docs/aws-identity-center.md).
