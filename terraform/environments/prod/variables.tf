variable "github_repo" {
  type        = string
  description = "GitHub repository in 'owner/repo' format"
}

variable "azure_subscription_id" {
  type        = string
  default     = "b95a33a4-6b60-47f9-9796-0a1046f49b32"
  description = "Azure Subscription ID"
}

variable "gcp_project_id" {
  type        = string
  default     = "travelops-capstone5-480111"
  description = "GCP Project ID"
}

variable "gcp_project_number" {
  type        = string
  default     = "411945726243"
  description = "GCP Project Number"
}

variable "mithilesh_email" {
  type    = string
  default = "008kaur.mithlesh@gmail.com"
}

variable "durgesh_email" {
  type    = string
  default = "durgesh.kumar308@gmail.com"
}
