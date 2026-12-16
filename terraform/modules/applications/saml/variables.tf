# --- SAML Provider ---

variable "name" {
  description = "Name of the SAML provider"
  type        = string
}

variable "acs_url" {
  description = "Assertion Consumer Service URL of the service provider"
  type        = string
}

variable "audience" {
  description = "Audience (service provider entity ID / issuer URL) of the service provider"
  type        = string
}

variable "signing_key" {
  description = "ID of the certificate key pair used to sign assertions"
  type        = string
}

variable "name_id_mapping" {
  description = "ID of the SAML property mapping that produces the NameID"
  type        = string
}

variable "name_id_policy" {
  description = "NameID format sent in assertions. Some service providers require the email address format."
  type        = string
  default     = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress"
}

variable "authorization_flow_uuid" {
  description = "UUID of the authorization flow"
  type        = string
}

variable "invalidation_flow_uuid" {
  description = "UUID of the invalidation flow"
  type        = string
}

# --- Application ---

variable "application_name" {
  description = "Name of the application"
  type        = string
}

variable "application_slug" {
  description = "Slug of the application"
  type        = string
}

variable "meta_launch_url" {
  description = "Launch URL for the application"
  type        = string
  default     = ""
}

variable "meta_description" {
  description = "Description of the application"
  type        = string
  default     = ""
}

variable "meta_publisher" {
  description = "Publisher of the application"
  type        = string
  default     = ""
}

variable "meta_icon" {
  description = "Icon for the application"
  type        = string
  default     = ""
}

variable "open_in_new_tab" {
  description = "Whether to open the application in a new tab"
  type        = bool
  default     = false
}

variable "policy_engine_mode" {
  description = "Policy engine mode for the application"
  type        = string
  default     = "any"
}

variable "application_group" {
  description = "Application group"
  type        = string
  default     = ""
}

variable "access_group_ids" {
  description = "IDs of the groups whose members may access the application. Nobody else can access the application."
  type        = list(string)
}

variable "backchannel_provider_ids" {
  description = "IDs of backchannel providers (e.g. SCIM) to attach to the application"
  type        = list(string)
  default     = []
}
