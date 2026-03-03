# Stretch Deliverables (Senior-Level)

## 1. Break Glass Account Governance Model

| Control | Specification |
|---------|---------------|
| **Account count** | Minimum 2; stored separately (e.g., distinct vault) |
| **Naming** | Clear, non-guessable (e.g., `bg-globaladmin-01`) |
| **Exclusion** | Excluded from ALL Conditional Access policies |
| **Exclusion** | Excluded from MFA (only if FIDO2/Hardware key required; else MFA with backup) |
| **Password** | 25+ chars, random, rotated per policy (e.g., quarterly) |
| **Usage** | Only for tenant-wide outage or CA lockout |
| **Monitoring** | Alert on any sign-in; require justification in ticket |
| **Review** | Quarterly audit of break glass use and exclusions |

### Break Glass Exclusion Checklist

- [ ] Excluded from Block Legacy Auth (if break glass uses legacy tooling)
- [ ] Excluded from Require MFA (document exception)
- [ ] Excluded from Device Compliance
- [ ] Excluded from Sign-In Risk block
- [ ] Excluded from Device Risk block
- [ ] Cloud app scope: None (or minimal) – break glass should have full access when used

---

## 2. Conditional Access Testing Ring Rollout Strategy

| Ring | Users | Duration | Success Criteria |
|------|-------|----------|------------------|
| **Ring 0** | Break glass + 2–3 IT admins | 1 week | No lockouts; policies apply as expected |
| **Ring 1** | Security team, IT support (~20) | 2 weeks | MFA, device compliance, risk policies validated |
| **Ring 2** | Pilot business group (~50) | 2 weeks | Feedback collected; false positives documented |
| **Ring 3** | 25% of org | 1 week | Metrics stable; no critical incidents |
| **Ring 4** | 100% | Ongoing | Full deployment; exceptions handled via process |

### Rollback Criteria

- Critical business function blocked with no workaround  
- Break glass needed more than once in a week  
- >5% of users unable to complete sign-in  

### Communication Cadence

- Ring 0: Internal only  
- Ring 1: Email to participants  
- Ring 2: Announcement + FAQ + support channel  
- Ring 3–4: Org-wide announcement + training  

---

## 3. User Communication and Change Management Plan

### Pre-Rollout (2 weeks before)

| Deliverable | Audience | Channel |
|-------------|----------|---------|
| "What's changing" email | All users | Email |
| MFA registration reminder | Users without MFA | Email + portal banner |
| FAQ document | All users | Intranet / SharePoint |
| Manager briefing | Managers | Meeting / Teams |

### During Rollout

| Deliverable | Audience | Channel |
|-------------|----------|---------|
| "We're live" announcement | All users | Email |
| Self-service MFA/device enrollment link | Users | Email, help desk |
| Known issues / workarounds | Support, managers | Internal Teams |

### Post-Rollout (1–2 weeks after)

| Deliverable | Audience | Channel |
|-------------|----------|---------|
| Success metrics summary | Leadership | Report |
| Lessons learned | Project team | Retro |
| FAQ updates | All users | Intranet |

### Sample Messaging

**Subject:** New sign-in requirements for Microsoft 365  

We are strengthening sign-in security. Starting [date], you will need to:
- Use multi-factor authentication (MFA) for all Microsoft 365 sign-ins  
- Use a compliant device for email access  
- Avoid legacy email clients (use Outlook, Outlook on the web, or approved mobile apps)  

[Register MFA now] | [FAQ] | [Contact IT]

---

## 4. False Positive Mitigation Workflow

```mermaid
flowchart TD
    A[User reports access blocked] --> B[Ticket created]
    B --> C{Block reason identified?}
    C -->|No| D[Check sign-in logs]
    D --> E[Identify CA policy]
    C -->|Yes| E
    E --> F{Valid business need?}
    F -->|No| G[User education / workaround]
    G --> H[Close ticket]
    F -->|Yes| I{Pattern or one-off?}
    I -->|One-off| J[Exception: exclude user temporarily]
    I -->|Pattern| K[Evaluate policy change]
    K --> L{Policy too strict?}
    L -->|Yes| M[Adjust policy - document]
    L -->|No| N[Create named group for exclusion]
    J --> O[Set exception expiry]
    M --> P[Test in ring]
    N --> P
    O --> H
    P --> Q[Deploy to production]
    Q --> H
```

### Common False Positives & Mitigations

| Scenario | Cause | Mitigation |
|----------|-------|------------|
| User on personal device | Device compliance block | Offer BYOD with MAM or require corporate device |
| Legacy app required | Legacy auth block | Move to modern auth; if not possible, time-bound exception + compensating controls |
| "Impossible travel" for VPN users | VPN exit nodes change | Add VPN IPs to trusted locations; tune Identity Protection |
| Admin locked out | PIM not activated | Ensure PIM activation flow is clear; add activation reminder |
| Service account blocked | MFA required | Use managed identities or exclude specific service accounts (document) |

### Exception Documentation Template

- **User/Group:**  
- **Policy:**  
- **Reason:**  
- **Expiry:**  
- **Compensating controls:**  
- **Approver:**  
