terraform {
  required_version = ">= 1.9.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 6.10"
    }
  }
}

provider "aws" {
  region = "ap-south-1" # Mumbai
}

provider "google" {
  project = var.gcp_project_id
  region  = "asia-south1" # Mumbai
}

variable "gcp_project_id" {
  type        = string
  description = "GCP Project ID for TravelOps Observability & DR"
}

variable "project_prefix" {
  type    = string
  default = "travelops-capstone5"
}

# 1. Primary Remote State Bucket (AWS S3 in ap-south-1)
resource "aws_s3_bucket" "tf_state" {
  bucket        = "${var.project_prefix}-tfstate-ap-south-1"
  force_destroy = true # Allows clean sandbox teardown after Viva

  tags = {
    Project     = "TravelOps-MultiCloud"
    Environment = "Bootstrap"
    Owner       = "Pradnya"
    CostCenter  = "FinOps-Governance"
  }
}

resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket                  = aws_s3_bucket.tf_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 2. State Locking Table (AWS DynamoDB)
resource "aws_dynamodb_table" "tf_locks" {
  name         = "${var.project_prefix}-tflocks"
  billing_mode = "PAY_PER_REQUEST" # Zero idle cost when team isn't running apply
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Project = "TravelOps-MultiCloud"
    Owner   = "Pradnya"
  }
}

# 3. Secondary Cross-Cloud State Mirror Bucket (GCP GCS in asia-south1)
resource "google_storage_bucket" "tf_state_dr" {
  name          = "${var.project_prefix}-tfstate-gcp-dr"
  location      = "ASIA-SOUTH1"
  storage_class = "NEARLINE"
  force_destroy = true

  versioning {
    enabled = true
  }

  uniform_bucket_level_access = true
}

output "s3_state_bucket" {
  value = aws_s3_bucket.tf_state.bucket
}

output "dynamodb_lock_table" {
  value = aws_dynamodb_table.tf_locks.name
}

output "gcp_dr_state_bucket" {
  value = google_storage_bucket.tf_state_dr.name
}
