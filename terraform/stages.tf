# Unmodified default stages that the custom flows below reuse.
data "authentik_stage" "default_authentication_password" {
  name = "default-authentication-password"
}

data "authentik_stage" "default_password_change_prompt" {
  name = "default-password-change-prompt"
}

data "authentik_stage" "default_password_change_write" {
  name = "default-password-change-write"
}

# Default authentication flow: username and password on one page, with a link to the recovery flow.
resource "authentik_stage_identification" "default_authentication" {
  name                      = "default-authentication-identification"
  user_fields               = ["email", "username"]
  password_stage            = data.authentik_stage.default_authentication_password.id
  recovery_flow             = authentik_flow.recovery.uuid
  case_insensitive_matching = true
  show_matched_user         = true
  pretend_user_exists       = true
  enable_remember_me        = true
}

# Recovery flow
resource "authentik_stage_identification" "recovery" {
  name                      = "recovery-identification"
  user_fields               = ["username", "email"]
  case_insensitive_matching = true
  show_matched_user         = true
  pretend_user_exists       = true
}

resource "authentik_stage_email" "recovery" {
  name                     = "recovery-email"
  use_global_settings      = true
  subject                  = "Authentik Password Reset"
  template                 = "email/password_reset.html"
  token_expiry             = "minutes=10"
  activate_user_on_success = true
  recovery_max_attempts    = 5
  recovery_cache_timeout   = "minutes=5"
  timeout                  = 10
}

resource "authentik_flow_stage_binding" "recovery_identification" {
  target               = authentik_flow.recovery.uuid
  stage                = authentik_stage_identification.recovery.id
  order                = 10
  evaluate_on_plan     = false
  re_evaluate_policies = true
}

resource "authentik_flow_stage_binding" "recovery_email" {
  target               = authentik_flow.recovery.uuid
  stage                = authentik_stage_email.recovery.id
  order                = 20
  evaluate_on_plan     = false
  re_evaluate_policies = true
}

resource "authentik_flow_stage_binding" "recovery_password_prompt" {
  target               = authentik_flow.recovery.uuid
  stage                = data.authentik_stage.default_password_change_prompt.id
  order                = 30
  evaluate_on_plan     = false
  re_evaluate_policies = true
}

resource "authentik_flow_stage_binding" "recovery_password_write" {
  target               = authentik_flow.recovery.uuid
  stage                = data.authentik_stage.default_password_change_write.id
  order                = 40
  evaluate_on_plan     = false
  re_evaluate_policies = true
}
