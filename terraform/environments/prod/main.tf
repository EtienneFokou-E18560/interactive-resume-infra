terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Configure after running terraform/bootstrap.
    # bucket         = "interactive-resume-prod-tfstate-123456789012"
    # key            = "prod/terraform.tfstate"
    # region         = "us-west-2"
    # dynamodb_table = "interactive-resume-prod-tf-locks"
    # encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  default_image = "${module.ecr.repository_url}:latest"
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
}

module "ecr" {
  source = "../../modules/ecr"

  project_name     = var.project_name
  environment      = var.environment
  keep_image_count = var.ecr_keep_image_count
}

module "alb" {
  source = "../../modules/alb"

  project_name               = var.project_name
  environment                = var.environment
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  container_port             = var.container_port
  health_check_path          = var.health_check_path
  certificate_arn            = var.acm_certificate_arn
  enable_deletion_protection = var.enable_deletion_protection
}

module "iam" {
  source = "../../modules/iam"

  project_name       = var.project_name
  environment        = var.environment
  aws_region         = var.aws_region
  github_repository  = var.github_repository
  ecr_repository_arn = module.ecr.repository_arn
  state_bucket_arn   = var.terraform_state_bucket_arn
  dynamodb_table_arn = var.terraform_state_lock_table_arn
}

module "ecs" {
  source = "../../modules/ecs"

  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  vpc_id                  = module.vpc.vpc_id
  public_subnet_ids       = module.vpc.public_subnet_ids
  target_group_arn        = module.alb.target_group_arn
  alb_security_group_id   = module.alb.security_group_id
  task_execution_role_arn = module.iam.ecs_task_execution_role_arn
  task_role_arn           = module.iam.ecs_task_role_arn
  container_image         = var.container_image != "" ? var.container_image : local.default_image
  container_port          = var.container_port
  cpu                     = var.cpu
  memory                  = var.memory
  desired_count           = var.desired_count
  next_public_site_url    = var.next_public_site_url
  contact_email           = var.contact_email
  resend_api_key          = var.resend_api_key
  log_retention_days      = var.log_retention_days
}
