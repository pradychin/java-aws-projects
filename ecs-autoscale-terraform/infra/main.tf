terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws     = { source = "hashicorp/aws", version = ">= 5.0" }
    archive = { source = "hashicorp/archive", version = ">= 2.4" }
  }
  # Fill via -backend-config flags during `terraform init`
  backend "s3" {}
}

provider "aws" { region = var.aws_region }

############################
# Conditional networking: explicit VPC/Subnets or default VPC
############################
locals { use_default_vpc = var.vpc_id == null }
# Choose exactly two subnets to be public. If the user didn’t pass any, use the first two.
locals {
  chosen_public_subnets = var.public_subnet_ids != null ? var.public_subnet_ids : slice(local.subnets, 0, 2)
}


data "aws_vpc" "selected" {
  count   = local.use_default_vpc ? 1 : 0
  default = true
}

data "aws_subnets" "selected" {
  count = local.use_default_vpc ? 1 : 0
  filter { 
      name = "vpc-id" 
      values = [data.aws_vpc.selected[0].id] 
    }
}

locals {
  vpc_id  = local.use_default_vpc ? data.aws_vpc.selected[0].id : var.vpc_id
  subnets = local.use_default_vpc ? data.aws_subnets.selected[0].ids : var.subnet_ids
}

############################
# ECR
############################
resource "aws_ecr_repository" "app" {
  name                 = var.ecr_repo_name
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
  force_delete = true  # add this to allow destroy even if images exist
}

############################
# CloudWatch Logs for ECS
############################
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.app_name}"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "lambda_metric" {
  name              = "/aws/lambda/${var.app_name}-metric"
  retention_in_days = 7
}

############################
# IAM: ECS Task Execution Role
############################
resource "aws_iam_role" "ecs_task_exec" {
  name = "${var.app_name}-ecsTaskExecRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "ecs-tasks.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_exec_policy" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

############################
# Security Groups
############################
resource "aws_security_group" "alb" {
  name        = "${var.app_name}-alb-sg"
  description = "ALB SG"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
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

resource "aws_security_group" "ecs" {
  name        = "${var.app_name}-ecs-sg"
  description = "ECS tasks SG"
  vpc_id      = local.vpc_id

  ingress {
    description     = "From ALB"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

############################
# ALB + Target Group + Listener
############################
resource "aws_lb" "app" {
  name               = "${var.app_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets = local.chosen_public_subnets
}

resource "aws_lb_target_group" "app" {
  name        = "${var.app_name}-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  target_type = "ip" # for Fargate

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 10
    path                = var.health_check_path   # <-- was "/actuator/health"
    matcher             = "200-399"
  }

}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"
  default_action { 
      type = "forward" 
      target_group_arn = aws_lb_target_group.app.arn 
    }
}

############################
# ECS Cluster, Task, Service (Fargate) – minimal & cost-aware
############################
resource "aws_ecs_cluster" "app" { name = "${var.app_name}-cluster" }

resource "aws_ecs_task_definition" "app" {
  family                   = var.app_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn

  container_definitions = jsonencode([
    {
      name      = var.app_name,
      image     = "${aws_ecr_repository.app.repository_url}:latest",
      essential = true,
      portMappings = [{
        containerPort = var.container_port,
        hostPort      = var.container_port,
        protocol      = "tcp"
      }],
      logConfiguration = {
        logDriver = "awslogs",
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs.name,
          awslogs-region        = var.aws_region,
          awslogs-stream-prefix = var.app_name
        }
      }
    }
  ])
}

resource "aws_ecs_service" "app" {
  name            = "${var.app_name}-svc"
  cluster         = aws_ecs_cluster.app.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count   # default 0 to avoid charges until testing
  launch_type     = "FARGATE"
  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  network_configuration {
    subnets          = local.chosen_public_subnets
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = var.app_name
    container_port   = var.container_port
  }

    # Allow time for the app to boot before health evaluations
    health_check_grace_period_seconds = var.health_check_grace_period_seconds

    # Safer deployments: auto-rollback on failed deployments
    deployment_circuit_breaker {
      enable   = true
      rollback = true
    }


  depends_on = [aws_lb_listener.http]
}

############################
# Lambda: publish custom metric on a slower schedule (cost-aware)
############################
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/handler.py"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_iam_role" "lambda_role" {
  name = "${var.app_name}-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "lambda.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "lambda_policy" {
  name = "${var.app_name}-lambda-inline"
  role = aws_iam_role.lambda_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   : "Allow",
        Action   : ["cloudwatch:GetMetricStatistics","cloudwatch:ListMetrics","cloudwatch:PutMetricData"],
        Resource : "*"
      },
      {
        Effect   : "Allow",
        Action   : ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"],
        Resource : "*"
      }
    ]
  })
}

resource "aws_lambda_function" "metric" {
  function_name = "${var.app_name}-metric"
  role          = aws_iam_role.lambda_role.arn
  handler       = "handler.lambda_handler"
  runtime       = "python3.12"
  filename      = data.archive_file.lambda_zip.output_path
  timeout       = 10
  environment {
    variables = {
      ALB_ARN          = aws_lb.app.arn
      TG_ARN           = aws_lb_target_group.app.arn
      METRIC_NAMESPACE = var.custom_metric_namespace
      METRIC_NAME      = var.custom_metric_name
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda_metric]
}

resource "aws_cloudwatch_event_rule" "schedule" {
  name                = "${var.app_name}-every-5m"
  schedule_expression = var.lambda_schedule_expression  # default: rate(5 minutes)
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.schedule.name
  target_id = "lambda"
  arn       = aws_lambda_function.metric.arn
}

resource "aws_lambda_permission" "allow_events" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.metric.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.schedule.arn
}

############################
# Application Auto Scaling
############################
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${aws_ecs_cluster.app.name}/${aws_ecs_service.app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "scale_out" {
  name               = "${var.app_name}-scale-out"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 60
    metric_aggregation_type = "Average"
    step_adjustment {
      metric_interval_lower_bound = 0
      scaling_adjustment          = 1
    }
  }
}

resource "aws_appautoscaling_policy" "scale_in" {
  name               = "${var.app_name}-scale-in"
  policy_type        = "StepScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  step_scaling_policy_configuration {
    adjustment_type         = "ChangeInCapacity"
    cooldown                = 120
    metric_aggregation_type = "Average"
    step_adjustment {
      metric_interval_upper_bound = 0
      scaling_adjustment          = -1
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "high_load" {
  alarm_name          = "${var.app_name}-high-load"
  namespace           = var.custom_metric_namespace
  metric_name         = var.custom_metric_name
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 2
  threshold           = var.scale_out_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_appautoscaling_policy.scale_out.arn]
}

resource "aws_cloudwatch_metric_alarm" "low_load" {
  alarm_name          = "${var.app_name}-low-load"
  namespace           = var.custom_metric_namespace
  metric_name         = var.custom_metric_name
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 5
  threshold           = var.scale_in_threshold
  comparison_operator = "LessThanOrEqualToThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_appautoscaling_policy.scale_in.arn]
}

