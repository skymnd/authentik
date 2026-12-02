output "provider_id" {
  description = "LDAP provider ID"
  value       = authentik_provider_ldap.ldap.id
}

output "service_account_username" {
  description = "Username for the LDAP service account"
  value       = authentik_user.service_account.username
}

output "service_account_password" {
  description = "Generated password for the LDAP service account"
  value       = random_password.service_account.result
  sensitive   = true
}
