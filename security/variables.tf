variable "project_name" {
  description = "Project identifier used in resource names."
  type        = string
}

variable "vpc_id" {
  description = "VPC in which security groups are created."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
}

variable "frontend_port" {
  description = "Frontend application port."
  type        = number
}

variable "backend_port" {
  description = "Backend application port."
  type        = number
}

variable "redis_port" {
  description = "Redis cache port."
  type        = number
}

