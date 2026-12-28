# ==============================================================================
# 1. AWS IAM Users & Sprint-Scoped Policies (Mithilesh & Durgesh)
# ==============================================================================
resource "aws_iam_user" "mithilesh" {
  name = "dev-mithilesh-terraform"
  path = "/developers/"
}

resource "aws_iam_access_key" "mithilesh" {
  user = aws_iam_user.mithilesh.name
}

# Mithilesh needs full Infra provisioning + S3/DynamoDB Terraform state access
resource "aws_iam_user_policy" "mithilesh_sprint2" {
  name = "TravelOps-Mithilesh-Sprint2-InfraPolicy"
  user = aws_iam_user.mithilesh.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ec2:*", "eks:*", "rds:*", "s3:*", "dynamodb:*", "elasticloadbalancing:*", "autoscaling:*", "kms:*", "logs:*", "ecr:*", "sts:GetCallerIdentity"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:UpdateAssumeRolePolicy", "iam:AttachRolePolicy", "iam:DetachRolePolicy", "iam:PutRolePolicy", "iam:DeleteRolePolicy", "iam:GetRolePolicy", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies", "iam:ListInstanceProfilesForRole", "iam:TagRole", "iam:CreateServiceLinkedRole"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = "arn:aws:iam::*:role/TravelOps-*"
      }
    ]
  })
}

resource "aws_iam_user" "durgesh" {
  name = "dev-durgesh-k8s-ops"
  path = "/developers/"
}

resource "aws_iam_access_key" "durgesh" {
  user = aws_iam_user.durgesh.name
}

# Durgesh needs EKS cluster access, ECR image push, VPN mesh, and Cost/Monitoring access
resource "aws_iam_user_policy" "durgesh_sprint3_5" {
  name = "TravelOps-Durgesh-Sprint3-5-K8sOpsPolicy"
  user = aws_iam_user.durgesh.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["eks:Describe*", "eks:List*", "eks:AccessKubernetesApi", "ecr:*", "ec2:*", "elasticloadbalancing:Describe*", "cloudwatch:*", "budgets:*", "ce:*", "sts:GetCallerIdentity"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Resource = [
          "arn:aws:s3:::travelops-capstone5-tfstate-ap-south-1",
          "arn:aws:s3:::travelops-capstone5-tfstate-ap-south-1/*"
        ]
      }
    ]
  })
}

# ==============================================================================
# 2. GCP IAM Role Bindings (Uses their personal Gmail accounts)
# ==============================================================================
resource "google_project_iam_member" "mithilesh_roles" {
  for_each = toset([
    "roles/container.admin",
    "roles/compute.networkAdmin",
    "roles/iam.serviceAccountUser",
    "roles/storage.objectAdmin"
  ])
  project = var.gcp_project_id
  role    = each.key
  member  = "user:${trimspace(var.mithilesh_email)}"
}

resource "google_project_iam_member" "durgesh_roles" {
  for_each = toset([
    "roles/container.admin",
    "roles/compute.admin",
    "roles/monitoring.admin",
    "roles/viewer"
  ])
  project = var.gcp_project_id
  role    = each.key
  member  = "user:${trimspace(var.durgesh_email)}"
}

# ==============================================================================
# 3. Outputs (Share Secret Keys privately via `terraform output -raw`)
# ==============================================================================
output "mithilesh_aws_access_key_id" {
  value = aws_iam_access_key.mithilesh.id
}

output "mithilesh_aws_secret_access_key" {
  value     = aws_iam_access_key.mithilesh.secret
  sensitive = true
}

output "durgesh_aws_access_key_id" {
  value = aws_iam_access_key.durgesh.id
}

output "durgesh_aws_secret_access_key" {
  value     = aws_iam_access_key.durgesh.secret
  sensitive = true
}
