# Zero Trust Conditional Access Project

Production-ready documentation package for a Zero Trust identity framework in hybrid Microsoft 365. Use for lab builds, portfolio projects, or implementation guides.

---

## Contents

| Document | Purpose |
|----------|---------|
| **01-BEFORE-AFTER.md** | Before/after security state transformation |
| **02-SECURITY-DEPTH.md** | Defender, device risk, named locations, sign-in risk; attack simulations |
| **03-METRICS.md** | Measurable outcomes, KPIs, dashboard queries |
| **04-ARCHITECTURE-AND-DIAGRAMS.md** | Architecture, policy matrix, enforcement flow, access model |
| **05-LINKEDIN-PROJECT-DESCRIPTION.md** | LinkedIn-ready project summary |
| **06-STRETCH-DELIVERABLES.md** | Break glass, rollout strategy, change management, false positive workflow |

---

## Quick Reference

### Target State

- 100% legacy authentication blocked
- 100% MFA enforcement
- Device compliance required for Exchange
- Privileged roles via PIM + Conditional Access
- Device risk and sign-in risk integrated
- Named locations and trusted networks

### Attack Scenarios Validated

- Password spray
- Compromised device
- Impossible travel

### Metrics to Report

- Legacy auth: 0 successful sign-ins
- Risky sign-in exposure: 30 days → 1 hour
- MFA coverage: 40% → 100%
- Admin attack surface: ~80% reduction via PIM

---

## Related

See `../Hybrid-Conditional-Access-Policy/` for corporate network–based CA policy scripts and setup.
