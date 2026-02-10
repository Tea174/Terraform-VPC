variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "project_name" {
  description = "Terraform VPC"
  type        = string
  default     = "tea-vpc-local"
}

variable "environment" {
  description = "local environment"
  type        = string
  default     = "dev"
}