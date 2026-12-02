variable "name" {
  description = "Name of the LDAP provider"
  type        = string
}

variable "application_name" {
  description = "Name of the LDAP application"
  type        = string
}

variable "application_slug" {
  description = "Slug of the LDAP application"
  type        = string
}

variable "base_dn" {
  description = "LDAP provider base DN"
  type        = string
}

variable "certificate" {
  description = "Authentik certificate key pair ID used by the LDAP provider"
  type        = string
}

variable "tls_server_name" {
  description = "DNS name clients use to connect to the LDAP outpost"
  type        = string
  default     = null
}

variable "bind_flow" {
  description = "LDAP bind flow ID"
  type        = string
}

variable "unbind_flow" {
  description = "LDAP unbind flow ID"
  type        = string
}

variable "user_members" {
  description = "User IDs for the application user group"
  type        = list(number)
  default     = []
}

variable "admin_members" {
  description = "User IDs for the application admin group"
  type        = list(number)
  default     = []
}
