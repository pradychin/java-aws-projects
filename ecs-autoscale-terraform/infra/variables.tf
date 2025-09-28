variable "aws_region"         { default = "us-east-1" }
variable "app_name"           { default = "grinder" }
variable "ecr_repo_name"      { default = "grinder" }
variable "container_port"     { default = 8080 }

# Keep costs low by default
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

# Health-check path the ALB uses against the container
variable "health_check_path" {
  description = "Path used by the ALB health check. Start with /hello for first bring-up; switch to /actuator/health after actuator is confirmed."
  type        = string
  default     = "/hello"
}

# Time (seconds) ECS gives the task before evaluating health checks during deployments
variable "health_check_grace_period_seconds" {
  description = "Grace period for ECS service before failing health checks."
  type        = number
  default     = 60
}
variable "desired_count" {
  description = "Initial desired task count for the ECS service (use 1 for first bring-up, 0 to stop for cost)."
  type        = number
  default     = 0
}

