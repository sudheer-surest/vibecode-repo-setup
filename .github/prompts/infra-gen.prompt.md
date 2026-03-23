---
name: infra-gen
description: Generate Terraform infrastructure code for an AWS service/application module
mode: edit
---

Generate production-grade Terraform code for the following infrastructure requirement.

**Infrastructure Need:** ${input:infraDescription}
**Environment:** ${input:environment}
**Service Name:** ${input:serviceName}

## What to Generate:

If creating a **new module** in `infra/modules/`:
1. `main.tf` — resource definitions
2. `variables.tf` — all input variables with descriptions and validation
3. `outputs.tf` — useful outputs for consuming modules
4. `README.md` — module documentation with usage example

If creating an **environment config** in `infra/environments/{env}/`:
1. Update/create `main.tf` — call modules with environment-specific values
2. Update `terraform.tfvars` — environment variable values
3. Update `backend.hcl` — state backend configuration

## Terraform Standards to Follow:

### Required Tags on ALL Resources
```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Service     = var.service_name
    Team        = var.team_name
    ManagedBy   = "terraform"
    CostCenter  = var.cost_center
  }
}
```

### Naming Convention
All resource names: `{project}-{environment}-{service}-{resource_type}`
Example: `saas-prod-user-ecs-service`

### Security Requirements
- S3: `acl = null, public access block = all true, versioning = enabled, encryption = SSE-KMS`
- RDS: `storage_encrypted = true, publicly_accessible = false, multi_az = (prod only), backup_retention = 7+`
- Security Groups: no inbound `0.0.0.0/0` except ALB port 443
- IAM: least privilege, no wildcard Actions without comment justification
- Secrets: AWS Secrets Manager, not SSM Parameter Store plaintext
- KMS: customer-managed keys for RDS, S3, Secrets Manager

### Terraform 1.8+ Check Blocks
Include assertion checks for critical security policies:
```hcl
check "encryption_enabled" {
  assert {
    condition     = aws_s3_bucket_server_side_encryption_configuration.main != null
    error_message = "S3 bucket must have encryption configured"
  }
}
```

### Variable Validation
```hcl
variable "environment" {
  type        = string
  description = "Deployment environment"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod"
  }
}
```

### Outputs
Every module must output:
- Resource IDs/ARNs needed by other modules
- DNS names/endpoints
- Security group IDs
- IAM role ARNs

## Common Infrastructure Patterns to Include Where Relevant:

**ECS Fargate Service:**
- Task definition with secrets from Secrets Manager
- CloudWatch log group with retention
- Auto-scaling (target tracking on CPU)
- Health check (application HTTP endpoint)
- Service discovery (AWS Cloud Map)

**RDS Aurora:**
- Cluster + instance(s)
- Parameter group
- Subnet group (isolated subnets)
- Security group (allow only from ECS)
- Enhanced monitoring role
- CloudWatch alarms (CPU, free storage, connections)

**ALB:**
- HTTPS listener (443) with ACM certificate
- HTTP→HTTPS redirect rule
- WAF association (production)
- Access logging to S3

**Networking:**
- Private subnets for compute
- Isolated subnets for databases
- VPC endpoints for S3 and Secrets Manager (cost saving)

After generating, list:
1. Any prerequisites (resources expected to exist)
2. Required GitHub Actions secrets/variables
3. Manual post-deploy steps (if any)
4. Estimated monthly cost (rough)
