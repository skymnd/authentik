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

variable "meta_launch_url" {
  description = "Launch URL shown for the application"
  type        = string
}

variable "meta_description" {
  description = "Description shown for the application"
  type        = string
}

variable "meta_publisher" {
  description = "Publisher shown for the application"
  type        = string
}

variable "meta_icon" {
  description = "Icon path shown for the application"
  type        = string
  default     = ""
}

variable "open_in_new_tab" {
  description = "Whether to open the application in a new tab"
  type        = bool
  default     = false
}

variable "application_group" {
  description = "Application group"
  type        = string
  default     = ""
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
