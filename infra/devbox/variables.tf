variable "aws_region" {
  default = "us-east-1"
}

variable "ami_id" {
  description = "Amazon Linux 2 AMI ID"
  default     = "ami-0c2b8ca1dad447f8a"  # us-east-1
}

variable "instance_type" {
  default = "t2.micro"
}

variable "key_name" {
  description = "Key pair name for EC2 SSH access"
  default     = "devbox-key"
}

variable "public_key_path" {
  description = "Path to the public key for EC2 login"
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the EC2"
  default     = "0.0.0.0/0"  # Replace with your IP CIDR like "203.0.113.5/32"
}
