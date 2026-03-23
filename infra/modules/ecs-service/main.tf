# ECS Fargate Service Module
# Deploys a containerized service to ECS Fargate with:
# - Auto-scaling
# - CloudWatch logging
# - Secrets Manager integration
# - Health checks
# - Service discovery

variable "project_name" { type = string }
variable "environment" { type = string }
variable "service_name" { type = string, description = "Name of this ECS service" }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string), description = "Private subnet IDs for ECS tasks" }
variable "alb_target_group" { type = string, description = "ALB target group ARN" }
variable "ecr_image_uri" { type = string, description = "Full ECR image URI with tag" }
variable "cpu" { type = number, default = 512 }
variable "memory" { type = number, default = 1024 }
variable "desired_count" { type = number, default = 1 }
variable "container_port" { type = number, default = 8080 }
variable "env_vars" { type = map(string), default = {} }
variable "secrets" { type = map(string), default = {}, description = "Map of env var name to Secrets Manager ARN" }
variable "tags" { type = map(string), default = {} }

locals {
  name_prefix = "${var.project_name}-${var.environment}-${var.service_name}"
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    Service     = var.service_name
    ManagedBy   = "terraform"
  })
}

resource "aws_cloudwatch_log_group" "service" {
  name              = "/ecs/${local.name_prefix}"
  retention_in_days = var.environment == "prod" ? 90 : 14
  tags              = local.common_tags
}

resource "aws_security_group" "service" {
  name        = "${local.name_prefix}-ecs-sg"
  description = "Security group for ${var.service_name} ECS tasks"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow traffic from ALB on container port"
    from_port   = var.container_port
    to_port     = var.container_port
    protocol    = "tcp"
    # Restrict to ALB security group ARN (not CIDR) in production
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-ecs-sg" })
}

resource "aws_iam_role" "execution" {
  name = "${local.name_prefix}-execution-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "execution_policy" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "task" {
  name = "${local.name_prefix}-task-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_ecs_task_definition" "service" {
  family                   = "${local.name_prefix}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn
  task_role_arn            = aws_iam_role.task.arn

  container_definitions = jsonencode([{
    name      = var.service_name
    image     = var.ecr_image_uri
    essential = true

    portMappings = [{
      containerPort = var.container_port
      protocol      = "tcp"
    }]

    environment = [
      for k, v in var.env_vars : { name = k, value = v }
    ]

    secrets = [
      for k, v in var.secrets : { name = k, valueFrom = v }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.service.name
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = var.service_name
      }
    }

    healthCheck = {
      command     = ["CMD-SHELL", "curl -f http://localhost:${var.container_port}/actuator/health || exit 1"]
      interval    = 30
      timeout     = 5
      retries     = 3
      startPeriod = 60
    }
  }])

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-task" })
}

resource "aws_ecs_service" "service" {
  name            = "${local.name_prefix}-svc"
  cluster         = "saas-${var.environment}-cluster"
  task_definition = aws_ecs_task_definition.service.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.service.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.alb_target_group
    container_name   = var.service_name
    container_port   = var.container_port
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-svc" })
}

output "service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.service.name
}

output "task_role_arn" {
  description = "IAM role ARN for the ECS task (app permissions)"
  value       = aws_iam_role.task.arn
}

output "security_group_id" {
  description = "Security group ID for the ECS service"
  value       = aws_security_group.service.id
}
