variable "aws_region" {
  type        = string
  description = "AWS region for all resources."
}

variable "project_name" {
  type        = string
  description = "Project name used in resource naming."
}

variable "environment" {
  type        = string
  description = "Environment name."
}

variable "github_repository" {
  type        = string
  description = "GitHub repo in org/repo format for OIDC trust."
}

variable "terraform_state_bucket_arn" {
  type        = string
  description = "ARN of the remote Terraform state bucket."
}

variable "terraform_state_lock_table_arn" {
  type        = string
  description = "ARN of the DynamoDB table used for Terraform state locking."
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "container_port" {
  type    = number
  default = 3000
}

variable "health_check_path" {
  type    = string
  default = "/"
}

variable "container_image" {
  type        = string
  description = "Container image URI. Leave empty to use ECR repo :latest."
  default     = ""
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "next_public_site_url" {
  type        = string
  description = "Public site URL injected into the Next.js container."
}

variable "contact_email" {
  type    = string
  default = "etienne56@gmail.com"
}

variable "resend_api_key" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Optional Resend API key stored in SSM for the contact form."
}

variable "acm_certificate_arn" {
  type        = string
  default     = ""
  description = "Optional ACM certificate ARN for HTTPS on the ALB."
}

variable "enable_deletion_protection" {
  type    = bool
  default = false
}

variable "ecr_keep_image_count" {
  type    = number
  default = 10
}

variable "log_retention_days" {
  type    = number
  default = 14
}
