variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "redis-cache-demo"
}

variable "container_image_tag" {
  type    = string
  default = "latest"
}

variable "ecs_desired_count" {
  type    = number
  default = 1
}
