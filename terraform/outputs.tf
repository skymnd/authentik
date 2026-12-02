# Used to retrieve passwords
output "ldap_service_accounts" {
  description = "Generated LDAP service account credentials, keyed by provider instance"
  value = {
    for key, ldap in module.ldap : key => {
      username = ldap.service_account_username
      password = ldap.service_account_password
    }
  }
  sensitive = true
}