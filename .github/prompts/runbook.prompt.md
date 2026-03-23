---
name: runbook
description: Generate an operational runbook for a service deployment, incident response, or operational procedure
mode: edit
---

Generate an operational runbook for the following procedure.

**Procedure:** ${input:procedureDescription}
**Service:** ${input:serviceName}

Save to `/docs/runbooks/{service-name}-{procedure-name}.md`

---

# Runbook: {Title}

**Service:** {Service Name}
**Last Updated:** {date}
**Owner:** {team name}
**On-call Escalation:** {PagerDuty routing key or contact}

---

## Overview

{1-2 sentences describing what this runbook covers and when to use it}

**Trigger:** When should you reach for this runbook?
- Alert: `{AlertName}` fires in CloudWatch/Datadog
- Symptom: {user-visible symptom}
- Scheduled: {if periodic maintenance}

---

## Prerequisites

### Access Required
- [ ] AWS Console access (role: `{role-name}`)
- [ ] GitHub access to this repository
- [ ] Jira access for incident tracking
- [ ] DataDog/CloudWatch access

### Tools Required
```bash
aws --version  # >= 2.x
kubectl version  # if K8s
terraform version  # >= 1.8, if IaC changes
```

---

## Steps

### Step 1: Assess Impact

```bash
# Check service health
aws ecs describe-services \
  --cluster saas-{env}-cluster \
  --services {service-name} \
  --region {region}

# Recent error rate
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name HTTPCode_Target_5XX_Count \
  --dimensions Name=LoadBalancer,Value={alb-arn} \
  --start-time $(date -u -v-30M +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 60 \
  --statistics Sum
```

**Expected output:** {describe what healthy vs unhealthy output looks like}

### Step 2: {Action}

```bash
# Command with explanation
{command}
```

⚠️ **Warning:** {any risk or irreversible action — always highlight}

✅ **Expected result:** {what success looks like}

### Step 3: {Action}

...

---

## Rollback Procedure

If the procedure causes issues:

```bash
# Rollback to previous ECS task definition
PREV_REVISION=$(aws ecs describe-task-definition \
  --task-definition {task-def-name} \
  --query 'taskDefinition.revision' \
  --output text)

aws ecs update-service \
  --cluster saas-{env}-cluster \
  --service {service-name} \
  --task-definition {task-def-name}:$((PREV_REVISION - 1)) \
  --force-new-deployment
```

---

## Verification

After completing the procedure, verify:

```bash
# Verify service is running
# Verify error rate has normalized
# Verify key business metrics
```

- [ ] Error rate < 0.1%
- [ ] All ECS tasks in RUNNING state
- [ ] Smoke tests passing
- [ ] No alerts firing

---

## Post-Incident

- [ ] Create Jira incident ticket: `INC-{number}`
- [ ] Complete incident timeline
- [ ] Schedule post-mortem (for P1/P2)
- [ ] Update this runbook with learnings
- [ ] Create follow-up tickets for root cause fix

---

## Escalation Path

1. **L1 (0-15min):** On-call engineer follows this runbook
2. **L2 (15-30min):** Escalate to service team lead
3. **L3 (30min+):** Escalate to engineering manager + CTO for P1

**PagerDuty:** {escalation policy name}
**Slack:** `#incidents` + `#platform-team`
**Severity Guide:**
- P1: All users impacted, data loss risk, security breach
- P2: Significant subset of users impacted
- P3: Minor degradation, workaround available
- P4: Cosmetic/informational
