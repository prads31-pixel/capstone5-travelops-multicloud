terraform {
  required_version = ">= 1.9.0"
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.4"
    }
  }
}

# Connects via VAULT_ADDR and VAULT_TOKEN environment variables
provider "vault" {}

# 1. Dynamic AWS Secrets Engine (Issues temporary IAM credentials with 15-min TTL)
resource "vault_aws_secret_backend" "aws" {
  path                      = "aws"
  region                    = "ap-south-1"
  default_lease_ttl_seconds = 900  # 15 minutes
  max_lease_ttl_seconds     = 3600 # 1 hour
}

resource "vault_aws_secret_backend_role" "dr_backup_role" {
  backend         = vault_aws_secret_backend.aws.path
  name            = "travelops-rds-backup"
  credential_type = "iam_user"

  policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["rds:DescribeDBInstances", "s3:PutObject", "s3:GetObject"]
        Resource = "*"
      }
    ]
  })
}

# 2. KV-v2 Secrets Engine for TravelOps Application & Database Config
resource "vault_mount" "kvv2" {
  path        = "travelops"
  type        = "kv"
  options     = { version = "2" }
  description = "TravelOps Multi-Cloud Application & DB Secrets"
}

resource "vault_kv_secret_v2" "app_config" {
  mount = vault_mount.kvv2.path
  name  = "prod/database"

  data_json = jsonencode({
    POSTGRES_USER = "travelops_admin"
    POSTGRES_DB   = "travelops_prod"
    CLOUD_REGION  = "AWS-Mumbai-ap-south-1"
  })
}
