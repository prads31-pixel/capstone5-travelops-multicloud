module "security_vault_iam" {
  source = "../../modules/security-vault-iam"

  github_repo        = var.github_repo
  gcp_project_id     = var.gcp_project_id
  gcp_project_number = var.gcp_project_number
  mithilesh_email    = var.mithilesh_email
  durgesh_email      = var.durgesh_email
}

output "aws_deploy_role_arn" {
  value = module.security_vault_iam.aws_deploy_role_arn
}

output "azure_managed_identity_client_id" {
  value = module.security_vault_iam.azure_managed_identity_client_id
}

output "gcp_dr_service_account_email" {
  value = module.security_vault_iam.gcp_dr_service_account_email
}

output "mithilesh_aws_access_key_id" {
  value = module.security_vault_iam.mithilesh_aws_access_key_id
}

output "mithilesh_aws_secret_access_key" {
  value     = module.security_vault_iam.mithilesh_aws_secret_access_key
  sensitive = true
}

output "durgesh_aws_access_key_id" {
  value = module.security_vault_iam.durgesh_aws_access_key_id
}

output "durgesh_aws_secret_access_key" {
  value     = module.security_vault_iam.durgesh_aws_secret_access_key
  sensitive = true
}
