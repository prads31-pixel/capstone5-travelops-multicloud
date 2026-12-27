# Sprint 1: Cross-Cloud OIDC Federation & Least-Privilege IAM
module "security_vault_iam" {
  source = "../../modules/security-vault-iam"

  github_repo        = var.github_repo
  gcp_project_id     = var.gcp_project_id
  gcp_project_number = var.gcp_project_number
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
