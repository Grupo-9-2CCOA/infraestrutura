module "network" {
  source = "./network"

  project_name          = var.project_name
  vpc_cidr              = var.vpc_cidr
  public_subnet_a_cidr  = var.public_subnet_a_cidr
  public_subnet_b_cidr  = var.public_subnet_b_cidr
  backend_subnet_a_cidr = var.backend_subnet_a_cidr
  backend_subnet_b_cidr = var.backend_subnet_b_cidr
  database_subnet_cidr  = var.database_subnet_cidr
}

module "security" {
  source = "./security"

  project_name  = var.project_name
  vpc_id        = module.network.vpc_id
  vpc_cidr      = var.vpc_cidr
  frontend_port = var.frontend_port
  backend_port  = var.backend_port
  redis_port    = var.redis_port
}

module "backup" {
  source = "./backup"

  project_name                = var.project_name
  backup_bucket_name          = var.backup_bucket_name
  backup_bucket_force_destroy = var.backup_bucket_force_destroy
  backup_retention_days       = var.backup_retention_days
  backup_alert_email          = var.backup_alert_email != null && var.backup_alert_email != "" ? var.backup_alert_email : var.alarm_email
  create_iam_policy           = var.create_ec2_instance_profile
}

module "compute" {
  source = "./compute"

  depends_on = [module.network]

  project_name           = var.project_name
  vpc_id                 = module.network.vpc_id
  vpc_cidr               = var.vpc_cidr
  public_subnet_a_id     = module.network.public_subnet_a_id
  public_subnet_b_id     = module.network.public_subnet_b_id
  backend_subnet_a_id    = module.network.backend_subnet_a_id
  backend_subnet_b_id    = module.network.backend_subnet_b_id
  database_subnet_id     = module.network.database_subnet_id
  frontend_a_sg_id       = module.security.frontend_a_sg_id
  frontend_b_sg_id       = module.security.frontend_b_sg_id
  backend_a_sg_id        = module.security.backend_a_sg_id
  backend_b_sg_id        = module.security.backend_b_sg_id
  mysql_sg_id            = module.security.mysql_sg_id
  frontend_instance_type = var.frontend_instance_type
  backend_instance_type  = var.backend_instance_type
  mysql_instance_type    = var.mysql_instance_type
  frontend_port          = var.frontend_port
  backend_port           = var.backend_port
  redis_port             = var.redis_port
  cache_ttl_seconds      = var.cache_ttl_seconds
  aws_region             = var.aws_region
  backend_image_uri      = local.resolved_backend_image_uri
  frontend_image_uri     = local.resolved_frontend_image_uri
  instance_profile_name  = local.ec2_instance_profile_name
  jwt_secret             = random_id.jwt_secret.b64_std
  cookie_secure          = var.alb_certificate_arn != null
  cors_allowed_origins   = var.app_domain == "" ? "" : "https://${var.app_domain},https://www.${var.app_domain}"
  mysql_database         = var.mysql_database
  mysql_user             = var.mysql_user
  mysql_password         = var.mysql_password
  backup_instance_type   = var.backup_instance_type
  backup_bucket_name     = module.backup.bucket_name
  backup_sns_topic_arn   = module.backup.sns_topic_arn
  backup_schedule        = var.backup_schedule
}

module "load_balancer" {
  source = "./load-balancer"

  project_name        = var.project_name
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = [module.network.public_subnet_a_id, module.network.public_subnet_b_id]
  alb_security_group  = module.security.alb_sg_id
  frontend_port       = var.frontend_port
  frontend_a_id       = module.compute.frontend_a_instance_id
  frontend_b_id       = module.compute.frontend_b_instance_id
  alb_certificate_arn = var.alb_certificate_arn
}

module "storage" {
  source = "./storage"
  count  = var.enable_data_lake ? 1 : 0

  project_name = var.project_name
}

module "observability" {
  source = "./observability"

  project_name            = var.project_name
  aws_region              = var.aws_region
  ec2_instance_ids        = module.compute.instance_ids
  alb_arn_suffix          = module.load_balancer.alb_arn_suffix
  target_group_arn_suffix = module.load_balancer.target_group_arn_suffix
  bucket_names            = var.enable_data_lake ? module.storage[0].bucket_names : {}
  alarm_email             = var.alarm_email
}

module "lambda_consumer" {
  source = "./lambda-consumer"

  project_name                     = var.project_name
  private_subnet_ids               = [module.network.backend_subnet_a_id, module.network.backend_subnet_b_id]
  lambda_security_group_id         = module.security.lambda_consumer_sg_id
  rabbitmq_host                    = module.compute.backend_a_private_ip
  rabbitmq_port                    = 5672
  rabbitmq_username                = var.rabbitmq_username
  rabbitmq_password                = var.rabbitmq_password
  rabbitmq_queue                   = "calendar.events.queue"
  google_calendar_id               = var.google_calendar_id
  google_calendar_credentials_file = var.google_calendar_credentials_file
  existing_lambda_role_arn         = var.lambda_existing_role_arn

  raw_bucket_name = var.raw_bucket_name != "" ? var.raw_bucket_name : try(module.storage[0].bronze_bucket_name, "")
  raw_bucket_arn  = var.raw_bucket_arn != "" ? var.raw_bucket_arn : try(module.storage[0].bronze_bucket_arn, "")
  backend_host    = module.compute.backend_a_private_ip
  backend_port    = var.backend_port
}
