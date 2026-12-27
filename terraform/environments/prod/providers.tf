terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.10"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 6.10"
    }
  }

  # Remote State Backend created in Sprint 1 Bootstrap
  backend "s3" {
    bucket         = "travelops-capstone5-tfstate-ap-south-1"
    key            = "prod/multicloud-travelops.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "travelops-capstone5-tflocks"
    encrypt        = true
  }
}

# Primary AWS Region (Mumbai)
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "TravelOps-MultiCloud"
      Environment = "Production"
      ManagedBy   = "Terraform"
    }
  }
}

# Secondary AWS Region (Hyderabad - Cross-Region RDS Read Replica)
provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"

  default_tags {
    tags = {
      Project     = "TravelOps-MultiCloud"
      Environment = "Production-DR"
      ManagedBy   = "Terraform"
    }
  }
}

# Microsoft Azure Provider (Pune / Central India)
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.azure_subscription_id
}

# Google Cloud Provider (Mumbai)
provider "google" {
  project = var.gcp_project_id
  region  = "asia-south1"
}
