variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources into"
  default     = "ap-south-1"
}

variable "project_name" {
  type        = string
  description = "Project identifier used in resource naming"
  default     = "devops-portfolio"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "dev"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  type        = bool
  description = "Set true for cost savings in dev, false for multi-AZ NAT HA"
  default     = true
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "image_tag" {
  type    = string
  default = "v1.0.0"
}

variable "min_size" {
  type    = number
  default = 1
}

variable "desired_capacity" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "allowed_ingress_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}
