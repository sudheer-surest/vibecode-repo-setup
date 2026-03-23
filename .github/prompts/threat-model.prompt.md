---
name: threat-model
description: Perform a STRIDE threat model for a feature or service and output findings with mitigations
mode: ask
---

Perform a STRIDE threat model for the following feature or service.

**Feature/Service:** ${input:featureOrService}

Search the codebase for relevant architecture context before starting.

---

## Threat Model Output

### 1. System Description
- What does this feature/service do?
- Key actors/users
- Trust boundaries (where does trust change?)
- Entry points (all ways data enters the system)
- Assets (what are we protecting?)

### 2. Data Flow Diagram
Describe the data flow using this format (suitable for Mermaid diagram):
```
[Actor] → [Entry Point] → [Service] → [Data Store]
                       ↓
              [External Service]
```

### 3. STRIDE Analysis

For each component, analyze each threat category:

#### S — Spoofing Identity
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| Attacker impersonates a tenant by forging JWT | Medium | Critical | JWT signed with RS256; JWKS endpoint validated on each request |
| ... | | | |

#### T — Tampering with Data
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| | | | |

#### R — Repudiation
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| | | | |

#### I — Information Disclosure
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| | | | |

#### D — Denial of Service
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| | | | |

#### E — Elevation of Privilege
| Threat | Likelihood | Impact | Mitigation |
|--------|-----------|--------|------------|
| | | | |

### 4. Risk Register

| ID | Threat | Severity | Likelihood | Risk Score | Status | Mitigation |
|----|--------|----------|-----------|------------|--------|------------|
| T1 | | CRITICAL | HIGH | | Open | |
| T2 | | HIGH | MEDIUM | | Mitigated | |

Risk Score = Severity × Likelihood (use 1-3 scale)

### 5. Security Requirements (for Implementation)
Derived from threat model — these MUST be implemented:
1. {Requirement from threat finding}
2. {Requirement from threat finding}
...

### 6. Security Test Cases
For each HIGH/CRITICAL threat, specify a test case:
- **Test ID:** ST-01
- **Threat:** T1
- **Test:** Attempt to access tenant-B data using tenant-A JWT
- **Expected:** 403 Forbidden, event logged

### 7. Residual Risks
Threats acknowledged and accepted (with justification):
- {Threat}: Accepted because {reason}, monitored by {alert/metric}

### 8. Recommendations
- Immediate (block deployment): {list}
- Short-term (next sprint): {list}
- Long-term (backlog): {list}
