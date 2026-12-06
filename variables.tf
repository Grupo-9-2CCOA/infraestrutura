variable "aws_region" {
  description = "AWS region in which the infrastructure will be provisioned."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project identifier used in resource names and tags."
  type        = string
  default     = "doces-com-amor"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$", var.project_name))
    error_message = "project_name must contain 3 to 40 lowercase letters, numbers, or hyphens, and cannot start or end with a hyphen."
  }
}

variable "enable_data_lake" {
  description = "Create the optional Bronze, Silver, and Gold S3 data lake. Keep disabled in AWS Academy accounts that deny Object Lock inspection."
  type        = bool
  default     = false
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_a_cidr" {
  description = "CIDR block for public subnet A."
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_b_cidr" {
  description = "CIDR block for public subnet B."
  type        = string
  default     = "10.0.2.0/24"
}

variable "backend_subnet_a_cidr" {
  description = "CIDR block for backend subnet A."
  type        = string
  default     = "10.0.3.0/24"
}

variable "backend_subnet_b_cidr" {
  description = "CIDR block for backend subnet B."
  type        = string
  default     = "10.0.4.0/24"
}

variable "database_subnet_cidr" {
  description = "CIDR block for the private MySQL subnet."
  type        = string
  default     = "10.0.5.0/24"
}

variable "frontend_instance_type" {
  description = "EC2 instance type used by both frontend instances."
  type        = string
  default     = "t3.micro"
}

variable "backend_instance_type" {
  description = "EC2 instance type used by both backend instances."
  type        = string
  default     = "t3.micro"
}

variable "mysql_instance_type" {
  description = "EC2 instance type used by the MySQL instance."
  type        = string
  default     = "t3.micro"
}

variable "frontend_port" {
  description = "TCP port exposed by each frontend to the ALB."
  type        = number
  default     = 80
}

variable "backend_port" {
  description = "TCP port exposed by each backend to its paired frontend."
  type        = number
  default     = 8080
}

variable "redis_port" {
  description = "TCP port served by the Redis cache."
  type        = number
  default     = 6379
}

variable "cache_ttl_seconds" {
  description = "TTL in seconds applied to cached dashboard and order-list entries."
  type        = number
  default     = 300
}

variable "raw_bucket_name" {
  description = "Optional existing S3 bucket name to store raw Google Calendar events."
  type        = string
  default     = ""
}

variable "raw_bucket_arn" {
  description = "Optional existing S3 bucket ARN to store raw Google Calendar events."
  type        = string
  default     = ""
}

variable "backend_image_uri" {
  description = "Optional complete backend image URI used to pin a version for rollback. By default, the latest ECR image is selected."
  type        = string
  default     = null
  nullable    = true
}

variable "frontend_image_uri" {
  description = "Optional complete frontend image URI used to pin a version for rollback. By default, the latest ECR image is selected."
  type        = string
  default     = null
  nullable    = true
}

variable "backend_repository_name" {
  description = "ECR repository containing backend images."
  type        = string
  default     = "doces-com-amor-backend"
}

variable "frontend_repository_name" {
  description = "ECR repository containing frontend images."
  type        = string
  default     = "doces-com-amor-frontend"
}

variable "google_calendar_secret_arn" {
  description = "Optional Secrets Manager ARN whose SecretString is the Google Calendar service-account JSON."
  type        = string
  default     = null
  nullable    = true
}

variable "google_calendar_id" {
  description = "Google Calendar identifier used by the application."
  type        = string
  default     = ""
}

variable "google_calendar_credentials_file" {
  description = "Optional path to the Google service-account JSON. When set, Terraform seeds the Lambda consumer secret automatically."
  type        = string
  default     = null
  nullable    = true
}

variable "rabbitmq_username" {
  description = "RabbitMQ username for Lambda consumer."
  type        = string
  default     = "guest"
}

variable "rabbitmq_password" {
  description = "RabbitMQ password for Lambda consumer."
  type        = string
  default     = "guest"
  sensitive   = true
}

variable "lambda_existing_role_arn" {
  description = "Existing IAM role ARN for the Lambda consumer. Use in accounts that deny iam:CreateRole (for example AWS Academy)."
  type        = string
  default     = null
  nullable    = true
}

variable "create_ec2_instance_profile" {
  description = "Create an IAM instance profile that allows EC2 instances to pull from ECR."
  type        = bool
  default     = true
}

variable "ec2_instance_profile_name" {
  description = "Existing instance profile used when IAM creation is restricted."
  type        = string
  default     = null
  nullable    = true
}

variable "mysql_database" {
  description = "Initial application database created in MySQL."
  type        = string
  default     = "doces_com_amor"

  validation {
    condition     = can(regex("^[A-Za-z0-9_]+$", var.mysql_database))
    error_message = "mysql_database may contain only letters, numbers, and underscores."
  }
}

variable "mysql_user" {
  description = "Application database user created in MySQL."
  type        = string
  default     = "admin"

  validation {
    condition     = can(regex("^[A-Za-z0-9_]+$", var.mysql_user))
    error_message = "mysql_user may contain only letters, numbers, and underscores."
  }
}

variable "mysql_password" {
  description = "Password for the MySQL application user. Supplied outside version control."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.mysql_password) >= 12
    error_message = "mysql_password must contain at least 12 characters."
  }
}

variable "alb_certificate_arn" {
  description = "Optional ACM certificate ARN. When set, an HTTPS listener is created on port 443."
  type        = string
  default     = null
  nullable    = true
}

variable "alarm_email" {
  description = "Optional email address subscribed to the SNS alarm topic. Confirmation is required."
  type        = string
  default     = null
  nullable    = true
}

variable "backup_alert_email" {
  description = "Optional administrator email subscribed to MySQL backup notifications. Defaults to alarm_email when empty."
  type        = string
  default     = null
  nullable    = true
}

variable "backup_bucket_name" {
  description = "Existing S3 bucket used for MySQL backups. When empty, a dedicated bucket is created."
  type        = string
  default     = ""
}

variable "backup_bucket_force_destroy" {
  description = "Allow Terraform to delete the backup bucket even when it contains objects."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Number of days to keep MySQL backups in S3 before expiring them."
  type        = number
  default     = 30

  validation {
    condition     = var.backup_retention_days > 0
    error_message = "backup_retention_days must be greater than zero."
  }
}

variable "backup_schedule" {
  description = "Cron expression (UTC, five fields) used to run the daily MySQL backup."
  type        = string
  default     = "0 3 * * *"
}

variable "backup_instance_type" {
  description = "EC2 instance type used by the MySQL backup host."
  type        = string
  default     = "t3.micro"
}
