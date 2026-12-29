variable "name_prefix" {
  type = string
}

variable "log_retention_days" {
  type    = number
  default = 14
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
