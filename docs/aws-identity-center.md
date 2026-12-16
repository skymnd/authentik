# AWS IAM Identity Center

Authentik is the identity source for AWS IAM Identity Center. Users sign in
with SAML and are provisioned with SCIM. What a user can do in AWS is decided
by Identity Center group assignments, which are managed in the `terraform-aws`
repository (`infrastructure/org`).

The Terraform lives in `terraform/`: the generic
`modules/applications/saml` module, plus the AWS SCIM resources and the
`aws_identity_center` module call in `main.tf`.

## How it fits together

- IAM Identity Center requires the SAML NameID to be an email address that
  **exactly matches the Identity Center username**. NameID and the SCIM
  `userName` are both the user's email.
- The application is bound to the groups in `access_groups` only. Nobody else
  can sign in or is provisioned.
- Groups are matched by display name, so the Authentik group names
  (`ergo-users`, `aws-admins`) are what `terraform-aws` looks up.

## Switching the identity source

Switching keeps Identity Center users, groups, memberships and assignments,
but only if usernames match. Do these in order:

1. **Back up** permission sets, users, groups and assignments
   (`aws sso-admin list-*`, `aws identitystore list-*`).
2. **Rename the existing Identity Center user** to the email of the matching
   Authentik user while Identity Center still uses its own directory. The user
   ID, and so memberships and assignments, are unchanged:

   ```sh
   aws identitystore update-user --region <region> \
     --identity-store-id <id> --user-id <user-id> \
     --operations '[{"AttributePath":"userName","AttributeValue":"<email>"}]'
   ```

3. In the AWS console: **IAM Identity Center > Settings > Identity source >
   Change identity source > External identity provider**. Note the **ACS URL**,
   **Issuer URL** (`audience`) and access portal URL. Keep the page open.
   The console may show the ACS URL on `*.sso.signin.aws`, while AWS sends sign-in
   requests with `*.signin.aws.amazon.com`. Authentik rejects a request whose ACS URL
   differs from the provider's, so use the `signin.aws.amazon.com` form (the error
   message shows the one AWS sends).
4. In `terraform.tfvars`, add the groups to `groups`, put users in them, set
   `aws_identity_center` (without `scim_url`), and `terraform apply`. See
   `terraform.tfvars.example`.
5. Download the provider metadata from Authentik (**Applications > Providers >
   the AWS provider > Metadata**), upload it in AWS and finish the change.
6. In AWS, enable **Automatic provisioning** and copy the SCIM endpoint and
   token (shown once).
7. Set `scim_url` and `aws_identity_center_scim_token`, keep
   `scim_dry_run = true`, apply, and check the SCIM sync log in Authentik.
8. Set `scim_dry_run = false` and apply. Check that your admin user has no
   duplicate in Identity Center and still has its assignments, then add other
   users.

## Rollback

In AWS: **Settings > Identity source > Change identity source > Identity
Center directory**. Assignments are kept. Users that only exist in Authentik
need a password reset.
