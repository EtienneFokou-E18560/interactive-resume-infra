output "application_url" {
  description = "Public URL for the resume application."
  value       = var.acm_certificate_arn != "" ? "https://${module.alb.alb_dns_name}" : "http://${module.alb.alb_dns_name}"
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_service_name" {
  value = module.ecs.service_name
}

output "github_actions_role_arn" {
  value       = module.iam.github_actions_role_arn
  description = "Set this as the AWS_ROLE_ARN GitHub Actions secret."
}

output "cloudwatch_log_group" {
  value = module.ecs.log_group_name
}
