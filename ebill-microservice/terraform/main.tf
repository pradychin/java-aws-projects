# Output ECR repository URL
output "ecr_repository_url" {
  value = aws_ecr_repository.ebill.repository_url
}
resource "aws_ecr_repository" "ebill" {
  name = "ebill"
  force_delete = true
}
provider "aws" {
  region = "us-east-1"
}

# -------------------------------------------
# EC2 Key Pair (replace with your public key)
# -------------------------------------------
resource "aws_key_pair" "ec2_key" {
  key_name   = "ebill-key"
  public_key = file("~/.ssh/ebill-key.pub")  # Adjust path if needed
}

# -------------------------------------------
# EC2 Security Group (allows SSH)
# -------------------------------------------
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-sg"
  description = "Allow SSH access"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # For demo purposes; restrict as needed
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# -------------------------------------------
# EC2 Instance in same VPC/Subnet as EFS
# -------------------------------------------
resource "aws_instance" "efs_helper_ec2" {
  ami                         = "ami-0c02fb55956c7d316"  # Amazon Linux 2 in us-east-1
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  key_name                    = aws_key_pair.ec2_key.key_name
  associate_public_ip_address = true

  tags = {
    Name = "efs-helper-ec2"
  }

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y amazon-efs-utils
              mkdir -p /mnt/efs
              mount -t efs ${aws_efs_file_system.ebill_efs.id}:/ /mnt/efs
              EOF
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
}

resource "aws_security_group" "ecs_sg" {
  vpc_id = aws_vpc.main.id
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_efs_file_system" "ebill_efs" {
  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }
}

resource "aws_efs_mount_target" "efs_mount" {
  file_system_id  = aws_efs_file_system.ebill_efs.id
  subnet_id       = aws_subnet.public.id
  security_groups = [aws_security_group.ecs_sg.id]
}

resource "aws_ecs_cluster" "ebill_cluster" {
  name = "ebill-cluster"
}

resource "aws_ecs_task_definition" "ebill_task" {
  family                   = "ebill-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "ebill-container"
      image     = "418295678250.dkr.ecr.us-east-1.amazonaws.com/ebill:latest"
      portMappings = [
        {
          containerPort = 8080
          hostPort      = 8080
        }
      ],
      mountPoints = [
        {
          sourceVolume  = "efs-volume"
          containerPath = "/mnt/efs"
          readOnly      = false
        }
      ]
    }
  ])

  volume {
    name = "efs-volume"
    efs_volume_configuration {
      file_system_id = aws_efs_file_system.ebill_efs.id
      root_directory = "/"
    }
  }
}

# ECS Task Execution Role for Fargate
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


resource "aws_ecs_service" "ebill_service" {
  name            = "ebill-service"
  cluster         = aws_ecs_cluster.ebill_cluster.id
  task_definition = aws_ecs_task_definition.ebill_task.arn
  desired_count   = 0
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = [aws_subnet.public.id]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }
}

resource "aws_api_gateway_rest_api" "api" {
  name        = "ebill-api"
  description = "API Gateway for ECS ebill service"
}

resource "aws_api_gateway_resource" "ebill" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "ebill"
}

resource "aws_api_gateway_method" "get_ebill" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.ebill.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "ecs_integration" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  resource_id = aws_api_gateway_resource.ebill.id
  http_method = aws_api_gateway_method.get_ebill.http_method
  integration_http_method = "POST"
  type                    = "HTTP_PROXY"
  uri                     = "http://${aws_ecs_service.ebill_service.name}.ecs.${var.region}.amazonaws.com:8080/ebill/data"
}

# ------------------------
# Internet Gateway
# ------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "ebill-igw"
  }
}

# ------------------------
# Updated Route Table
# ------------------------
resource "aws_route_table" "main_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "ebill-main-rt"
  }
}

# ------------------------
# Associate Subnet with Route Table
# ------------------------
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.main_rt.id
}

# Add this at the end of your existing main.tf

resource "aws_vpc_endpoint" "efs_endpoint" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.us-east-1.efs"
  vpc_endpoint_type = "Interface"
#   subnet_ids        = [aws_subnet.main.id]  # Adjust if using multiple subnets
  subnet_ids = [aws_subnet.public.id]

  security_group_ids = [aws_security_group.efs_sg.id]  # Ensure this SG allows TCP 2049

  private_dns_enabled = true

  tags = {
    Name = "efs-endpoint"
  }
}

resource "aws_security_group" "efs_sg" {
  name        = "efs-sg"
  description = "Allow NFS access to EFS"
  vpc_id      = aws_vpc.main.id

  ingress {
    description      = "Allow NFS from VPC"
    from_port        = 2049
    to_port          = 2049
    protocol         = "tcp"
    cidr_blocks      = ["10.0.0.0/16"] # or more restrictive like ECS SG CIDR or SG ref
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name = "efs-sg"
  }
}

# ------------------------
# Outputs for Debugging
# ------------------------
output "internet_gateway_id" {
  value = aws_internet_gateway.igw.id
}

output "route_table_id" {
  value = aws_route_table.main_rt.id
}


# Output blocks for resource IDs and ARNs
output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_id" {
  value = aws_subnet.public.id
}

output "security_group_id" {
  value = aws_security_group.ecs_sg.id
}

output "efs_file_system_id" {
  value = aws_efs_file_system.ebill_efs.id
}

output "efs_mount_target_id" {
  value = aws_efs_mount_target.efs_mount.id
}

output "ecs_cluster_id" {
  value = aws_ecs_cluster.ebill_cluster.id
}

output "ecs_service_id" {
  value = aws_ecs_service.ebill_service.id
}

output "ecs_task_definition_arn" {
  value = aws_ecs_task_definition.ebill_task.arn
}

output "api_gateway_id" {
  value = aws_api_gateway_rest_api.api.id
}
output "ec2_public_ip" {
  value = aws_instance.efs_helper_ec2.public_ip
}
output "ec2_instance_id" {
  value = aws_instance.efs_helper_ec2.id
}