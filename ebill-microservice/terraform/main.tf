provider "aws" {
  region = "us-east-1"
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

resource "aws_ecs_service" "ebill_service" {
  name            = "ebill-service"
  cluster         = aws_ecs_cluster.ebill_cluster.id
  task_definition = aws_ecs_task_definition.ebill_task.arn
  desired_count   = 1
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
