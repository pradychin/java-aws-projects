provider "aws" {
  region = var.aws_region
}

resource "aws_key_pair" "devbox_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

resource "aws_security_group" "devbox_sg" {
  name        = "devbox-sg"
  description = "Allow SSH access"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "devbox" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.devbox_key.key_name
  vpc_security_group_ids      = [aws_security_group.devbox_sg.id]
  user_data                   = file("${path.module}/user_data.sh")

  tags = {
    Name = "Devbox"
  }
}

# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Create Internet Gateway
resource "aws_internet_gateway" "default_igw" {
  vpc_id = data.aws_vpc.default.id

  tags = {
    Name = "default-vpc-igw"
  }
}

# Update default route table to use IGW for outbound traffic
resource "aws_route" "default_route" {
  route_table_id         = data.aws_vpc.default.main_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.default_igw.id
}

