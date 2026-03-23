---
applyTo: "infra/**/*.tf,infra/**/*.tfvars,infra/**/*.hcl"
---

# Infrastructure as Code — Terraform Standards

## Terraform Version & Setup
- Terraform >= 1.8 with HCL2 syntax
- AWS Provider >= 5.x — pin exact versions in `required_providers`
- Remote state: S3 backend with DynamoDB locking (never local state in CI)
- Workspace strategy: one workspace per environment (`dev`, `staging`, `prod`)
- State file per service module — avoid monolithic state

```hcl
# Every root module requires this block
terraform {
  required_version = ">= 1.8"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    # configured via -backend-config per environment
  }
}
```

## Module Structure
```
infra/
├── modules/              # Reusable, versioned modules
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md     # Required for all modules
│   ├── ecs-service/
│   ├── rds/
│   ├── cognito/
│   ├── alb/
│   └── secrets/
├── environments/
│   ├── dev/
│   │   ├── main.tf       # Calls modules, minimal logic
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── backend.hcl
│   ├── staging/
│   └── prod/
└── policies/             # OPA/Sentinel policy files
```

## Naming Conventions
- Resources: `{project}-{environment}-{service}-{resource_type}`
- Example: `saas-prod-auth-rds-cluster`, `saas-dev-web-ecs-service`
- Variables: snake_case
- Outputs: snake_case, prefixed with resource type: `rds_cluster_endpoint`

## Required Tagging (all resources)
```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Team        = var.team_name
    ManagedBy   = "terraform"
    CostCenter  = var.cost_center
    Service     = var.service_name
  }
}
# Merge with resource-specific tags:
# tags = merge(local.common_tags, { Name = "specific-resource-name" })
```

## Security Requirements
- S3 buckets: ACL disabled, public access blocked, versioning enabled, encryption at rest (SSE-S3/KMS)
- Security groups: no `0.0.0.0/0` on inbound except for ALB port 443
- RDS: Multi-AZ enabled in staging/prod, encrypted, no public access, automated backups 7+ days
- IAM: Least privilege — never `"*"` in Action or Resource unless explicitly justified in comment
- Secrets: AWS Secrets Manager only — NEVER SSM Parameter Store plaintext
- ALB: HTTPS only, redirect HTTP → HTTPS, TLS 1.2 minimum, WAF enabled in prod
- KMS: Customer-managed keys for all sensitive data (RDS, S3, Secrets Manager)

```hcl
# ❌ NEVER — overly permissive
resource "aws_iam_policy" "bad_example" {
  policy = jsonencode({
    Statement = [{ Action = "*", Resource = "*", Effect = "Allow" }]
  })
}

# ✅ ALWAYS — least privilege
resource "aws_iam_policy" "ecs_task_policy" {
  policy = jsonencode({
    Statement = [
      {
        Effect = "Allow"
        Action = ["secretsmanager:GetSecretValue"]
        Resource = "arn:aws:secretsmanager:${var.region}:${var.account_id}:secret:${var.project}/${var.environment}/*"
      }
    ]
  })
}
```

## ECS Fargate Standards
- Task definition: CPU/memory sized per service (not default)
- Always use task role (not execution role) for app-level AWS API calls
- Secrets injected via `secrets` block (Secrets Manager) — never env vars for sensitive values
- Log driver: `awslogs` to CloudWatch with log retention policy (30/90/365 days by env)
- Fargate Platform version: `LATEST` pinned to current stable in tfvars
- Health check: application-level HTTP endpoint, not TCP

## RDS Aurora Standards
- Aurora Serverless v2 for non-prod, provisioned cluster for prod
- Always in private subnets — never public
- Separate parameter groups per environment
- Automated backups: 7 days dev, 14 days staging, 35 days prod
- Performance Insights enabled in staging/prod
- Enhanced monitoring: 60-second interval
- `deletion_protection = true` in staging and prod

## Networking
- VPC: 3 AZs, public/private/isolated subnet tiers
- Public subnets: ALB only
- Private subnets: ECS tasks, Lambda
- Isolated subnets: RDS, ElastiCache (no internet access — not even NAT)
- NAT Gateway: one per AZ in prod, single NAT in dev/staging
- VPC Flow Logs enabled in all environments

## Terraform Check Blocks (1.8+)
```hcl
check "rds_backup_enabled" {
  assert {
    condition     = aws_rds_cluster.main.backup_retention_period >= 7
    error_message = "RDS backup retention must be at least 7 days"
  }
}
```

## CI/CD & State
- Pull requests: `terraform fmt -check`, `terraform validate`, `tflint`, `tfsec`/`checkov`
- PRs get `terraform plan` output as comment (never `terraform apply` on PR)
- Apply: only on merge to main, targeting specific environment via workflow dispatch
- `terraform destroy` requires manual approval + is blocked in prod by OPA policy

## Documentation
- Every module MUST have a `README.md` with: purpose, inputs, outputs, example usage
- Complex expressions require inline comments
- Use `description` field on ALL variables and outputs — no exceptions
