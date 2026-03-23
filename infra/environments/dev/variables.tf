variable "project_name" {
  type        = string
  description = "Name of the SaaS project, used as prefix for all resources"
  validation {
    condition     = length(var.project_name) <= 16 && can(regex("^[a-z][a-z0-9-]+$", var.project_name))
    error_message = "project_name must be lowercase alphanumeric with hyphens, max 16 chars"
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod"
  }
}

variable "aws_region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "us-east-1"
}

variable "team_name" {
  type        = string
  description = "Team name for resource tagging"
  default     = "platform"
}

variable "cost_center" {
  type        = string
  description = "Cost center code for billing tagging"
  default     = "engineering"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  type        = list(string)
  description = "List of AZs to use (min 2 for staging/prod, 1 acceptable for dev)"
}

variable "rds_instance_class" {
  type        = string
  description = "RDS instance class or 'db.serverless' for Aurora Serverless v2"
  default     = "db.serverless"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ARN of the ACM certificate for HTTPS on the ALB"
  default     = ""
}

variable "ecr_registry" {
  type        = string
  description = "ECR registry base URL (e.g. 123456789.dkr.ecr.us-east-1.amazonaws.com)"
  default     = ""
}

variable "image_tag" {
  type        = string
  description = "Docker image tag to deploy"
  default     = "latest"
}
