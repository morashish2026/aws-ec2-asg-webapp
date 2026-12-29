locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "vpc" {
  source             = "../../modules/vpc"
  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  single_nat_gateway = var.single_nat_gateway
}

module "ecr" {
  source          = "../../modules/ecr"
  repository_name = "${local.name_prefix}-webapp"
}

module "alb" {
  source                = "../../modules/alb"
  name_prefix           = local.name_prefix
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  allowed_ingress_cidrs = var.allowed_ingress_cidrs
}

module "monitoring" {
  source                  = "../../modules/monitoring"
  name_prefix             = local.name_prefix
  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
}

module "iam" {
  source        = "../../modules/iam"
  name_prefix   = local.name_prefix
  log_group_arn = module.monitoring.log_group_arn
}

module "compute" {
  source                = "../../modules/compute"
  name_prefix           = local.name_prefix
  aws_region            = var.aws_region
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn
  instance_profile_name = module.iam.instance_profile_name
  ecr_repo_url          = module.ecr.repository_url
  image_tag             = var.image_tag
  log_group_name        = module.monitoring.log_group_name
  instance_type         = var.instance_type
  min_size              = var.min_size
  desired_capacity      = var.desired_capacity
  max_size              = var.max_size
}
