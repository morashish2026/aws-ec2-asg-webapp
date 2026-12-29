output "alb_url" {
  description = "Public URL of the Application Load Balancer"
  value       = "http://${module.alb.alb_dns_name}"
}

output "ecr_repository_url" {
  description = "ECR repository URL for pushing Docker images"
  value       = module.ecr.repository_url
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.compute.asg_name
}

output "cloudwatch_log_group" {
  description = "CloudWatch Log Group for application logs"
  value       = module.monitoring.log_group_name
}
