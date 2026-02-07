variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "my_ip_cidr" {
  type        = string
  description = "Your public IP CIDR, e.g. 1.2.3.4/32"
}