resource "authentik_user" "admins" {
  for_each = var.admins

  username = each.value.username
  email    = var.admin_emails[each.key]
  name     = each.value.name
}

resource "authentik_user" "users" {
  for_each = var.users

  username = each.value.username
  email    = var.user_emails[each.key]
  name     = each.value.name
}

resource "authentik_user" "service_accounts" {
  for_each = var.service_accounts

  username   = each.value.username
  name       = each.value.name
  type       = "service_account"
  path       = "goauthentik.io/service-accounts"
  attributes = each.value.attributes
}

resource "authentik_group" "groups" {
  for_each = var.groups

  name         = each.key
  is_superuser = each.value.is_superuser
  users        = local.group_memberships[each.key]
}

module "oauth2" {
  source   = "./modules/applications/oauth2"
  for_each = var.oauth2_providers

  name                    = each.value.name
  client_type             = each.value.client_type
  grant_types             = each.value.grant_types
  access_token_validity   = each.value.access_token_validity
  refresh_token_threshold = each.value.refresh_token_threshold
  signing_key             = data.authentik_certificate_key_pair.oauth2.id
  property_mappings = concat([
    data.authentik_property_mapping_provider_scope.openid.id,
    data.authentik_property_mapping_provider_scope.email.id,
    data.authentik_property_mapping_provider_scope.profile.id,
    ],
    each.key == "nextcloud" ? [authentik_property_mapping_provider_scope.nextcloud.id] : [],
    each.key == "coder" ? [data.authentik_property_mapping_provider_scope.offline_access.id] : [],
    each.key == "litellm" ? [authentik_property_mapping_provider_scope.litellm.id] : []
  )
  allowed_redirect_uris    = each.value.allowed_redirect_uris
  sub_mode                 = each.value.sub_mode
  logout_method            = each.value.logout_method
  logout_uri               = each.value.logout_uri
  application_name         = each.value.application_name
  application_slug         = each.value.application_slug
  meta_launch_url          = each.value.meta_launch_url
  meta_description         = each.value.meta_description
  meta_publisher           = each.value.meta_publisher
  meta_icon                = each.value.meta_icon
  open_in_new_tab          = each.value.open_in_new_tab
  policy_engine_mode       = each.value.policy_engine_mode
  application_group        = each.value.available_everywhere ? local.application_groups.everywhere : local.application_groups.home
  authentication_flow_uuid = authentik_flow.authentication.uuid
  authorization_flow_uuid  = authentik_flow.authorization.uuid
  invalidation_flow_uuid   = authentik_flow.invalidation.uuid
  user_members             = local.application_users[each.key]
  admin_members            = local.application_admins[each.key]
}

module "proxy" {
  source   = "./modules/applications/proxy"
  for_each = var.proxy_providers

  name                     = each.value.name
  access_token_validity    = each.value.access_token_validity
  external_host            = each.value.external_host
  internal_host            = each.value.internal_host
  mode                     = each.value.mode
  application_name         = each.value.application_name
  application_slug         = each.value.application_slug
  meta_launch_url          = each.value.meta_launch_url
  meta_description         = each.value.meta_description
  meta_publisher           = each.value.meta_publisher
  meta_icon                = each.value.meta_icon
  open_in_new_tab          = each.value.open_in_new_tab
  policy_engine_mode       = each.value.policy_engine_mode
  application_group        = each.value.available_everywhere ? local.application_groups.everywhere : local.application_groups.home
  authentication_flow_uuid = authentik_flow.authentication.uuid
  authorization_flow_uuid  = authentik_flow.authorization.uuid
  invalidation_flow_uuid   = authentik_flow.invalidation.uuid
  user_members             = local.application_users[each.key]
  admin_members            = local.application_admins[each.key]
}

module "ldap" {
  source   = "./modules/applications/ldap"
  for_each = var.ldap_providers

  name              = each.value.name
  application_name  = each.value.application_name
  application_slug  = each.value.application_slug
  meta_launch_url   = each.value.meta_launch_url
  meta_description  = each.value.meta_description
  meta_publisher    = each.value.meta_publisher
  meta_icon         = each.value.meta_icon
  open_in_new_tab   = each.value.open_in_new_tab
  application_group = each.value.available_everywhere ? local.application_groups.everywhere : local.application_groups.home
  base_dn           = each.value.base_dn
  certificate       = data.authentik_certificate_key_pair.ldap_outpost.id
  tls_server_name   = each.value.tls_server_name
  bind_flow         = authentik_flow.authentication.uuid
  unbind_flow       = authentik_flow.invalidation.uuid
  user_members      = local.application_users[each.key]
  admin_members     = local.application_admins[each.key]
}

module "aws_identity_center" {
  source = "./modules/applications/saml"
  count  = var.aws_identity_center == null ? 0 : 1

  name                     = "Provider for ${var.aws_identity_center.application_name}"
  acs_url                  = var.aws_identity_center.acs_url
  audience                 = var.aws_identity_center.audience
  signing_key              = data.authentik_certificate_key_pair.aws_saml.id
  name_id_mapping          = data.authentik_property_mapping_provider_saml.email.id
  authorization_flow_uuid  = authentik_flow.authorization.uuid
  invalidation_flow_uuid   = authentik_flow.invalidation.uuid
  application_name         = var.aws_identity_center.application_name
  application_slug         = var.aws_identity_center.application_slug
  meta_launch_url          = var.aws_identity_center.launch_url
  meta_description         = var.aws_identity_center.meta_description
  meta_publisher           = var.aws_identity_center.meta_publisher
  meta_icon                = var.aws_identity_center.meta_icon
  application_group        = local.application_groups.everywhere
  access_group_ids         = local.aws_access_group_ids
  backchannel_provider_ids = [for p in authentik_provider_scim.aws : p.id]
}

# IAM Identity Center matches the SAML NameID to the SCIM userName, so both
# must be the email address. It also rejects the "photos" attribute.
resource "authentik_property_mapping_provider_scim" "aws_user" {
  count = local.aws_scim_enabled ? 1 : 0

  # Sorts after the default user mapping so that these keys win when merged.
  name       = "zz AWS SCIM User"
  expression = <<EOF
return {
    "photos": None,
    "userName": request.user.email,
}
EOF
}

# Provisions the members of the access groups into IAM Identity Center. Created
# only once SCIM has been enabled in AWS and scim_url is set.
resource "authentik_provider_scim" "aws" {
  count = local.aws_scim_enabled ? 1 : 0

  name               = "AWS IAM Identity Center SCIM"
  url                = var.aws_identity_center.scim_url
  token              = var.aws_identity_center_scim_token
  compatibility_mode = "aws"
  dry_run            = var.aws_identity_center.scim_dry_run

  exclude_users_service_account = true
  group_filters                 = local.aws_access_group_ids

  property_mappings = [
    data.authentik_property_mapping_provider_scim.user.id,
    authentik_property_mapping_provider_scim.aws_user[0].id,
  ]
  property_mappings_group = [
    data.authentik_property_mapping_provider_scim.group.id,
  ]
}

resource "authentik_outpost" "embedded" {
  name               = "authentik Embedded Outpost"
  type               = "proxy"
  protocol_providers = [for k, v in module.proxy : v.provider_id]
}

resource "authentik_outpost" "ldap" {
  name               = "LDAP Outpost"
  type               = "ldap"
  protocol_providers = [for k, v in module.ldap : v.provider_id]
  service_connection = var.ldap_outpost_service_connection_id
}

# LiteLLM reads its role from the litellm_role claim (GENERIC_USER_ROLE_ATTRIBUTE).
# Members of "LiteLLM Admins" administer the proxy, everyone else who can sign in
# (members of "LiteLLM Users", enforced by the application bindings) is a normal user.
resource "authentik_property_mapping_provider_scope" "litellm" {
  name       = "LiteLLM Role"
  scope_name = "litellm"
  expression = <<EOF
groups = [group.name for group in user.groups.all()]

return {
    "litellm_role": "proxy_admin" if "LiteLLM Admins" in groups else "internal_user",
}
EOF
}

resource "authentik_property_mapping_provider_scope" "nextcloud" {
  name       = "Nextcloud Profile"
  scope_name = "nextcloud"
  expression = <<EOF
# Extract all groups the user is a member of
groups = [group.name for group in user.groups.all()]

# In Nextcloud, administrators must be members of a fixed group called "admin".

# If a user is in "Nextcloud admins", ensure that "admin" is appended to their group list.
if "Nextcloud Admins" in groups and "admin" not in groups:
    groups.append("admin")

return {
    "name": request.user.name,
    "groups": groups,
    # Set a quota by using the "nextcloud_quota" property in the user's attributes
    "quota": user.group_attributes().get("nextcloud_quota", None),
}
EOF
}

