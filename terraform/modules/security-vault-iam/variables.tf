variable "github_repo" {
  type        = string
  description = "GitHub org/repo in format 'username/capstone5-travelops-multicloud'"
}

variable "gcp_project_id" {
  type = string
}

variable "gcp_project_number" {
  type = string
}

variable "dr_bucket_name" {
  type        = string
  default     = "travelops-capstone5-dr-backups"
}
