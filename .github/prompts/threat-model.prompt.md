---
name: threat-model
description: Perform a STRIDE threat model for a feature or service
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
| | | | |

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
| T1 | | CRITICAL/HIGH/MEDIUM/LOW | HIGH/MEDIUM/LOW | | Open/Mitigated | |

Risk Score = Severity × Likelihood (use 1-3 scale)

### 5. Security Requirements
Derived from threat findings — these MUST be implemented:
1. {Requirement}
2. {Requirement}
