variable "authentik_url" {
  description = "The URL of the authentik instance"
  type        = string
  sensitive   = true
}

variable "authentik_token" {
  description = "API token for authentik"
  type        = string
  sensitive   = true
}

variable "admins" {
  description = "Map of admin users (non-sensitive fields: username, name, groups)"
  type = map(object({
    username     = string
    name         = string
    groups       = optional(list(string), [])
    admin_groups = optional(list(string), [])
  }))
  default = {}
}

variable "admin_emails" {
  description = "Map of admin user emails, keyed to match admins"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "users" {
  description = "Map of users (non-sensitive fields: username, name, groups)"
  type = map(object({
    username     = string
    name         = string
    groups       = optional(list(string), [])
    admin_groups = optional(list(string), [])
  }))
  default = {}
}

variable "user_emails" {
  description = "Map of user emails, keyed to match users"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "service_accounts" {
  description = "Map of service accounts to create"
  type = map(object({
    username     = string
    name         = string
    groups       = optional(list(string), [])
    admin_groups = optional(list(string), [])
    attributes   = optional(string, "{}")
  }))
  default = {}
}

variable "groups" {
  description = "Map of groups to manage"
  type = map(object({
    is_superuser = optional(bool, false)
  }))
  default = {}
}

variable "oauth2_providers" {
  # grant_types: providers created on recent authentik versions start with no
  # allowed grant types, so every sign-in fails with invalid_request. Set it for
  # new providers. Leaving it unset keeps an existing provider's setting.
  description = "Map of OAuth2/OIDC providers"
  type = map(object({
    name                    = string
    client_type             = optional(string, "confidential")
    grant_types             = optional(list(string))
    access_token_validity   = optional(string, "minutes=5")
    refresh_token_threshold = optional(string, "hours=1")
    allowed_redirect_uris = optional(list(object({
      redirect_uri_type = optional(string, "authorization")
      url               = string
      matching_mode     = optional(string, "strict")
    })), [])
    sub_mode             = optional(string, "hashed_user_id")
    logout_method        = optional(string, "backchannel")
    logout_uri           = optional(string)
    application_name     = string
    application_slug     = string
    meta_launch_url      = string
    meta_description     = string
    meta_publisher       = string
    meta_icon            = optional(string, "")
    open_in_new_tab      = optional(bool, false)
    policy_engine_mode   = optional(string, "any")
    available_everywhere = optional(bool, false)
  }))
  default = {}
}

variable "proxy_providers" {
  description = "Map of proxy providers"
  type = map(object({
    name                  = string
    access_token_validity = optional(string)
    external_host         = string
    internal_host         = optional(string, "")
    mode                  = optional(string, "forward_single")
    application_name      = string
    application_slug      = string
    meta_launch_url       = string
    meta_description      = string
    meta_publisher        = string
    meta_icon             = optional(string, "")
    open_in_new_tab       = optional(bool, false)
    policy_engine_mode    = optional(string, "any")
    available_everywhere  = optional(bool, false)
  }))
  default = {}
}

variable "ldap_providers" {
  description = "Map of LDAP providers"
  type = map(object({
    name                 = string
    application_name     = string
    application_slug     = string
    meta_launch_url      = string
    meta_description     = string
    meta_publisher       = string
    meta_icon            = optional(string, "")
    open_in_new_tab      = optional(bool, false)
    available_everywhere = optional(bool, false)
    base_dn              = string
    tls_server_name      = string
  }))
  default = {}
}

variable "aws_identity_center" {
  description = <<EOT
AWS IAM Identity Center integration (SAML sign-in plus optional SCIM provisioning).
Leave null to skip. Fill acs_url and audience after switching the Identity Center
identity source to an external IdP, and scim_url after enabling automatic provisioning.
access_groups must be keys of var.groups; only their members can sign in or are provisioned.
EOT
  type = object({
    acs_url          = string
    audience         = string
    launch_url       = optional(string, "")
    access_groups    = list(string)
    scim_url         = optional(string)
    scim_dry_run     = optional(bool, true)
    application_name = optional(string, "AWS")
    application_slug = optional(string, "aws")
    meta_icon        = optional(string, "")
    meta_description = optional(string, "AWS access portal (IAM Identity Center).")
    meta_publisher   = optional(string, "Amazon Web Services")
  })
  default = null
}

variable "aws_identity_center_scim_token" {
  description = "SCIM access token from AWS IAM Identity Center"
  type        = string
  default     = null
  sensitive   = true
}

# This should be able to be turned into a data block in the future
variable "ldap_outpost_service_connection_id" {
  description = "UUID of the local Docker service connection used to deploy the LDAP outpost"
  type        = string
  default     = "401f2dd0-8204-4c6b-a12f-495a760768ff"
}

variable "roles" {
  description = "Map of roles"
  type = map(object({
    name = string
  }))
  default = {}
}
