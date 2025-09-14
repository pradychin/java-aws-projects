variable "aws_region"         { default = "us-east-1" }
variable "app_name"           { default = "grinder" }
variable "ecr_repo_name"      { default = "grinder" }
variable "container_port"     { default = 8080 }

# Keep costs low by default
variable "desired_count"      { default = 0 }  # start with 0 tasks; bump to 1 when testing
variable "min_capacity"       { default = 0 }
variable "max_capacity"       { default = 2 }

# Lambda schedule (reduce invocations while idle)
variable "lambda_schedule_expression" { default = "rate(5 minutes)" }

# Custom metric
variable "custom_metric_namespace" { default = "Custom/ECSAutoscaling" }
variable "custom_metric_name"      { default = "fetch.autoscale.metric" }

# Step scaling thresholds
variable "scale_out_threshold" { default = 100 }
variable "scale_in_threshold"  { default = 20 }

# Networking: set these to use a specific VPC/subnets; leave null to use default VPC
variable "vpc_id"    { 
        type = string      
        default = null 
        }
variable "subnet_ids"{ 
    type = list(string)
    default = null 
}

variable "manage_igw" {
  description = "Create/attach an Internet Gateway and set up public routing for selected subnets"
  type        = bool
  default     = false
}

# (Optional) pick two subnets to make public; if null we’ll pick first two automatically
variable "public_subnet_ids" {
  description = "Exactly two subnet IDs to associate with the public route table (ALB/ECS). If null, first two from local.subnets are used."
  type        = list(string)
  default     = null
}

