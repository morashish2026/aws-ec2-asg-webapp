variable "name_prefix" {
  type        = string
  description = "Prefix for resource names"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  type        = bool
  description = "Use a single NAT Gateway to minimize cost (set false for multi-AZ NAT HA)"
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
