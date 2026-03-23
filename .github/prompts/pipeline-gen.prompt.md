---
name: pipeline-gen
description: Generate a complete GitHub Actions CI/CD pipeline for a service with all security scans, tests, and deployment stages
mode: edit
---

Generate a complete production-grade GitHub Actions CI/CD pipeline for the following service.

**Service:** ${input:serviceName}
**Language/Stack:** ${input:stack}
**Deploy Target:** AWS ECS Fargate

Save to `.github/workflows/ci-{service-name}.yml`

## Required Pipeline Stages (in order):

### Stage 1: Fast Feedback (run in parallel, fail-fast)
1. **Lint & Format Check**
   - Java: Spotless + Checkstyle
   - TypeScript: ESLint + Prettier --check
   - Python: Ruff check
   - Terraform: `terraform fmt -check` + `tflint`

2. **Unit Tests with Coverage**
   - Run with coverage gates (80% line, 70% branch)
   - Fail if gates not met
   - Upload coverage to Codecov or similar

3. **Secret Scanning**
   - Gitleaks: scan entire git history for secrets
   - Fail on any finding

### Stage 2: Security Analysis (after lint passes)
4. **SAST — CodeQL**
   - Language-appropriate query suite: `security-and-quality`
   - Upload results to GitHub Advanced Security

5. **Dependency Vulnerability Scan**
   - Java: OWASP Dependency-Check, fail on CVSS ≥ 7.0
   - TS/Node: `npm audit --audit-level high`
   - Python: `pip-audit`, fail on HIGH/CRITICAL

6. **Jira Ticket Validation** (PR only)
   - Validate PR title matches `^[A-Z]+-[0-9]+:`
   - Fail PR if no valid Jira ticket in title

### Stage 3: Integration Tests (sequential)
7. **Integration Tests**
   - Java: Testcontainers (PostgreSQL + LocalStack)
   - TS: MSW + testing-library
   - Python: pytest with docker compose

8. **Contract Tests** (Pact)
   - Run consumer pact tests
   - Publish pacts to Pact Broker
   - Run `can-i-deploy` check

### Stage 4: Build & Container Security
9. **Build Container Image**
   - Multi-stage Docker build
   - Tag with: `{sha}`, `{branch}`, `{version}` (releases only)
   - Push to Amazon ECR

10. **Container Image Scan — Trivy**
    - Scan built image for CVEs
    - Fail on CRITICAL or HIGH severity
    - Upload results to GitHub Advanced Security

11. **SBOM Generation**
    - Generate with Syft in SPDX format
    - Attach to GitHub release artifacts
    - Sign with cosign (production releases)

### Stage 5: Deploy
12. **Deploy to Staging** (main branch only)
    - ECS task definition update
    - Blue/green deployment via CodeDeploy
    - Wait for health check

13. **Smoke Tests** (post-staging deploy)
    - Playwright/k6 critical path validation

14. **Deploy to Production** (release tags only, manual approval)
    - Require 1 manual approval via GitHub Environments
    - Same blue/green deployment
    - Automatic rollback on health check failure

15. **Pact Broker — Record Deployment**
    - `pact-broker record-deployment` after successful deploy

16. **Jira Auto-Transition** (on merge)
    - Move linked Jira ticket to "In Review" or "Done"

## Pipeline Security Requirements:
- All secrets from GitHub Actions Secrets (never hardcoded)
- Minimal permissions: `permissions: contents: read` default, elevated only where needed
- Pin all action versions to commit SHA (e.g., `actions/checkout@{sha}`)
- Use OIDC for AWS authentication — never long-lived access keys

## Template to Generate:
```yaml
name: CI/CD — {Service Name}

on:
  push:
    branches: [main, 'release/**']
    paths: ['services/{service-name}/**', '.github/workflows/ci-{service-name}.yml']
  pull_request:
    branches: [main]
    paths: ['services/{service-name}/**']

permissions:
  contents: read        # Default minimal permissions
  security-events: write # For CodeQL/Trivy upload

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

env:
  SERVICE: {service-name}
  ECR_REPO: ${{ vars.AWS_ACCOUNT_ID }}.dkr.ecr.${{ vars.AWS_REGION }}.amazonaws.com/{service-name}

jobs:
  # ... (generate all jobs as described above)
```
