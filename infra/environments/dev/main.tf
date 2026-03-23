terraform {
  required_version = ">= 1.8"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    # Populated via -backend-config=backend.hcl
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    Team       = var.team_name
    CostCenter = var.cost_center
  }
}

# ─── Networking ─────────────────────────────────────────────────────
module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region
  cidr_block   = var.vpc_cidr
  azs          = var.availability_zones
  tags         = local.common_tags
}

# ─── Auth (AWS Cognito) ──────────────────────────────────────────────
module "cognito" {
  source = "../../modules/cognito"

  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
}

# ─── Database (RDS Aurora PostgreSQL) ───────────────────────────────
module "rds" {
  source = "../../modules/rds"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.isolated_subnet_ids
  instance_class     = var.rds_instance_class
  tags               = local.common_tags

  depends_on = [module.vpc]
}

# ─── Load Balancer ───────────────────────────────────────────────────
module "alb" {
  source = "../../modules/alb"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = var.acm_certificate_arn
  tags              = local.common_tags

  depends_on = [module.vpc]
}

# ─── ECS Services ────────────────────────────────────────────────────
module "api_gateway_service" {
  source = "../../modules/ecs-service"

  project_name     = var.project_name
  environment      = var.environment
  service_name     = "api-gateway"
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  alb_target_group = module.alb.api_target_group_arn
  ecr_image_uri    = "${var.ecr_registry}/api-gateway:${var.image_tag}"
  cpu              = 512
  memory           = 1024
  desired_count    = var.environment == "prod" ? 2 : 1
  tags             = local.common_tags

  env_vars = {
    SPRING_PROFILES_ACTIVE = var.environment
    AWS_REGION             = var.aws_region
  }

  secrets = {
    DB_URL_SECRET = module.rds.secret_arn
  }

  depends_on = [module.vpc, module.rds, module.alb]
}
