resource "authentik_provider_ldap" "ldap" {
  name            = var.name
  base_dn         = var.base_dn
  bind_flow       = var.bind_flow
  unbind_flow     = var.unbind_flow
  certificate     = var.certificate
  tls_server_name = var.tls_server_name
  mfa_support     = true
}

resource "authentik_application" "app" {
  name               = var.application_name
  slug               = var.application_slug
  meta_launch_url    = var.meta_launch_url
  meta_description   = var.meta_description
  meta_publisher     = var.meta_publisher
  meta_icon          = var.meta_icon
  protocol_provider  = authentik_provider_ldap.ldap.id
  open_in_new_tab    = var.open_in_new_tab
  policy_engine_mode = "any"
  group              = var.application_group
}

resource "authentik_group" "app_users" {
  name  = "${var.application_name} Users"
  users = concat(var.user_members, [authentik_user.service_account.id])
}

resource "authentik_group" "app_admins" {
  name  = "${var.application_name} Admins"
  users = var.admin_members
}

resource "authentik_policy_binding" "app_users" {
  target = authentik_application.app.uuid
  group  = authentik_group.app_users.id
  order  = 0
}

resource "authentik_policy_binding" "app_admins" {
  target = authentik_application.app.uuid
  group  = authentik_group.app_admins.id
  order  = 1
}

resource "random_password" "service_account" {
  length  = 32
  special = true
}

resource "authentik_user" "service_account" {
  username   = "${var.application_slug}-ldapservice"
  name       = "${var.application_name} LDAP Service Account"
  type       = "service_account"
  path       = "goauthentik.io/service-accounts"
  password   = random_password.service_account.result
  roles      = [authentik_rbac_role.ldap_search.id]
  attributes = jsonencode({ "goauthentik.io/user/token-expires" = false })
}

resource "authentik_rbac_role" "ldap_search" {
  name = "${var.application_slug} LDAP Search"
}

resource "authentik_rbac_permission_role" "ldap_search" {
  role       = authentik_rbac_role.ldap_search.id
  model      = "authentik_providers_ldap.ldapprovider"
  permission = "authentik_providers_ldap.search_full_directory"
  object_id  = authentik_provider_ldap.ldap.id
}
