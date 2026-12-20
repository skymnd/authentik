data "authentik_certificate_key_pair" "oauth2" {
  name = "oauth2-signing"
}

data "authentik_certificate_key_pair" "aws_saml" {
  name = "aws-saml-signing"
}

data "authentik_certificate_key_pair" "ldap_outpost" {
  name              = "ldap-outpost"
  fetch_key         = false
  fetch_certificate = false
}

data "authentik_property_mapping_provider_scope" "openid" {
  managed = "goauthentik.io/providers/oauth2/scope-openid"
}

data "authentik_property_mapping_provider_scope" "email" {
  managed = "goauthentik.io/providers/oauth2/scope-email"
}

data "authentik_property_mapping_provider_scope" "profile" {
  managed = "goauthentik.io/providers/oauth2/scope-profile"
}

# Refresh tokens, so apps such as Coder keep their sessions past the short access token lifetime.
data "authentik_property_mapping_provider_scope" "offline_access" {
  managed = "goauthentik.io/providers/oauth2/scope-offline_access"
}

# NameID for AWS IAM Identity Center, which requires the email address format.
data "authentik_property_mapping_provider_saml" "email" {
  managed = "goauthentik.io/providers/saml/email"
}

data "authentik_property_mapping_provider_scim" "user" {
  managed = "goauthentik.io/providers/scim/user"
}

data "authentik_property_mapping_provider_scim" "group" {
  managed = "goauthentik.io/providers/scim/group"
}
