variable "name" {
  type        = string
  description = "Base name for RDS resources"
}

variable "db_name" {
  type        = string
  default     = "appdb"
}

variable "username" {
  type        = string
  default     = "appadmin"
}

variable "engine_version" {
  type        = string
  default     = "8.0"
}

variable "instance_class" {
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  type        = number
  default     = 20
}

variable "my_ip_cidr" {
  type        = string
  description = "Your public IP in CIDR form, e.g. 1.2.3.4/32, used to allow MySQL access"
}

variable "publicly_accessible" {
  type    = bool
  default = true
}
