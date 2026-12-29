variable "repository_name" {
  type        = string
  description = "Name of the ECR repository"
}

variable "force_delete" {
  type        = bool
  description = "Allow deleting repository even if it contains images"
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
