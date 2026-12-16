output "provider_id" {
  description = "ID of the SAML provider"
  value       = authentik_provider_saml.saml.id
}

output "application_uuid" {
  description = "UUID of the application"
  value       = authentik_application.app.uuid
}

output "metadata_download_url_path" {
  description = "Path (relative to the authentik URL) of the IdP metadata to upload to the service provider"
  value       = "/api/v3/providers/saml/${authentik_provider_saml.saml.id}/metadata/?download"
}
