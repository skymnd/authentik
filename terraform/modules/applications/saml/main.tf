resource "authentik_provider_saml" "saml" {
  name               = var.name
  authorization_flow = var.authorization_flow_uuid
  invalidation_flow  = var.invalidation_flow_uuid
  acs_url            = var.acs_url
  audience           = var.audience
  sp_binding         = "post"

  signing_kp             = var.signing_key
  sign_assertion         = true
  name_id_mapping        = var.name_id_mapping
  default_name_id_policy = var.name_id_policy
}

resource "authentik_application" "app" {
  name               = var.application_name
  slug               = var.application_slug
  meta_launch_url    = var.meta_launch_url
  meta_description   = var.meta_description
  meta_publisher     = var.meta_publisher
  meta_icon          = var.meta_icon
  protocol_provider  = authentik_provider_saml.saml.id
  open_in_new_tab    = var.open_in_new_tab
  policy_engine_mode = var.policy_engine_mode
  group              = var.application_group

  backchannel_providers = var.backchannel_provider_ids
}

resource "authentik_policy_binding" "access" {
  for_each = { for idx, id in var.access_group_ids : tostring(idx) => id }

  target = authentik_application.app.uuid
  group  = each.value
  order  = tonumber(each.key)
}
