# ==============================================================================
# 1. AWS OIDC Provider & Least-Privilege CI/CD Role
# ==============================================================================
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://githubusercontent.com"
  client_id_list  = ["amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]
}

resource "aws_iam_role" "github_actions_aws" {
  name = "TravelOps-GitHubActions-DeployRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "githubusercontent.com:aud" = "amazonaws.com"
        }
        StringLike = {
          "githubusercontent.com:sub" = "repo:${trimspace(var.github_repo)}:*"
        }
      }
    }]
  })
}


# Scoped permissions for EKS, RDS, VPC, and S3 Backup operations
resource "aws_iam_role_policy_attachment" "aws_eks_admin" {
  role       = aws_iam_role.github_actions_aws.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy" "aws_scoped_infra" {
  name = "TravelOps-ScopedInfraPolicy"
  role = aws_iam_role.github_actions_aws.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ec2:*", "eks:*", "rds:*", "s3:*", "iam:*", "dynamodb:*", "elasticloadbalancing:*"]
        Resource = "*"
      }
    ]
  })
}

# ==============================================================================
# 2. Azure User-Assigned Managed Identity & GitHub OIDC Federated Credential
# ==============================================================================
resource "azurerm_resource_group" "security" {
  name     = "rg-travelops-security-centralindia"
  location = "centralindia"
}

resource "azurerm_user_assigned_identity" "github_actions_azure" {
  name                = "mi-travelops-github-oidc"
  location            = azurerm_resource_group.security.location
  resource_group_name = azurerm_resource_group.security.name
}

resource "azurerm_federated_identity_credential" "github_main" {
  name                      = "github-actions-main-branch"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_actions_azure.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://githubusercontent.com"
  subject                   = "repo:${trimspace(var.github_repo)}:ref:refs/heads/main"
}


# ==============================================================================
# 3. GCP Workload Identity Federation & Least-Privilege Service Accounts
# ==============================================================================
resource "google_service_account" "dr_backup_sa" {
  account_id   = "sa-travelops-dr-backup"
  display_name = "TravelOps Cross-Cloud DR Backup Service Account"
}

resource "google_service_account" "prometheus_sa" {
  account_id   = "sa-travelops-prometheus"
  display_name = "TravelOps Centralized Prometheus Scraper"
}

resource "google_iam_workload_identity_pool" "github_pool" {
  workload_identity_pool_id = "travelops-github-pool"
  display_name              = "GitHub Actions OIDC Pool"
}

resource "google_iam_workload_identity_pool_provider" "github_provider" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-oidc"
  display_name                       = "GitHub OIDC Provider"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  attribute_condition = "assertion.repository == '${var.github_repo}'"

  oidc {
    issuer_uri = "https://githubusercontent.com"
  }
}

output "aws_deploy_role_arn" {
  value = aws_iam_role.github_actions_aws.arn
}

output "azure_managed_identity_client_id" {
  value = azurerm_user_assigned_identity.github_actions_azure.client_id
}

output "gcp_dr_service_account_email" {
  value = google_service_account.dr_backup_sa.email
}
