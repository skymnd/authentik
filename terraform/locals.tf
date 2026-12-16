locals {
  application_groups = {
    home       = "Available at home/through VPN"
    everywhere = "Available Everywhere"
  }


  group_memberships = {
    for group in keys(var.groups) : group => concat(
      [for key, user in authentik_user.admins : user.id if contains(var.admins[key].groups, group)],
      [for key, user in authentik_user.users : user.id if contains(var.users[key].groups, group)],
      [for key, user in authentik_user.service_accounts : user.id if contains(var.service_accounts[key].groups, group)],
    )
  }

  all_app_keys = toset(concat(keys(var.oauth2_providers), keys(var.proxy_providers), keys(var.ldap_providers)))

  application_users = {
    for app_key in local.all_app_keys : app_key => concat(
      [for key, user in authentik_user.admins : user.id if contains(var.admins[key].groups, app_key) || contains(var.admins[key].admin_groups, app_key)],
      [for key, user in authentik_user.users : user.id if contains(var.users[key].groups, app_key) || contains(var.users[key].admin_groups, app_key)],
      [for key, user in authentik_user.service_accounts : user.id if contains(var.service_accounts[key].groups, app_key) || contains(var.service_accounts[key].admin_groups, app_key)],
    )
  }

  aws_scim_enabled = try(var.aws_identity_center.scim_url, null) != null

  aws_access_group_ids = var.aws_identity_center == null ? [] : [
    for g in var.aws_identity_center.access_groups : authentik_group.groups[g].id
  ]

  application_admins = {
    for app_key in local.all_app_keys : app_key => concat(
      [for key, user in authentik_user.admins : user.id if contains(var.admins[key].admin_groups, app_key)],
      [for key, user in authentik_user.users : user.id if contains(var.users[key].admin_groups, app_key)],
      [for key, user in authentik_user.service_accounts : user.id if contains(var.service_accounts[key].admin_groups, app_key)],
    )
  }

}
