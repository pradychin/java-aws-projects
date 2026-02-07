provider "aws" {
  region = var.aws_region
}

module "cloudtrail" {
  source = "../../modules/cloudtrail"
  trail_name        = "permission-recorder-dev"
  cloudwatch_prefix = "/cloudtrail/permission-recorder"
}

module "rds" {
  source = "../../modules/rds"

  name     = "permission-recorder-dev"
  my_ip_cidr = var.my_ip_cidr
}

module "app_role" {
  source = "../../modules/app_role"
  name   = "PermissionRecorderAppRole"
}


output "rds_endpoint" {
  value = module.rds.endpoint
}

output "rds_port" {
  value = module.rds.port
}

output "rds_db_name" {
  value = module.rds.db_name
}

output "rds_secret_arn" {
  value = module.rds.secret_arn
}
output "app_role_arn" {
  value = module.app_role.role_arn
}
