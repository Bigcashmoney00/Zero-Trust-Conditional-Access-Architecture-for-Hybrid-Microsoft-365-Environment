# Zero Trust Project Metrics

## Measurable Outcomes

### Primary KPIs

| Metric | Before | After | Measurement |
|--------|--------|-------|-------------|
| **Legacy auth sign-in attempts** | N/A (allowed) | 0 successful | Sign-in logs: `ClientAppUsed` = Legacy; `ResultType` = 0 |
| **Risky sign-in exposure window** | 30 days (default) | 1 hour | Identity Protection risk policy: user risk auto-remediation |
| **MFA enforcement coverage** | ~40% | 100% | Sign-in logs: % of sign-ins with MFA completed |
| **Privileged account lateral movement surface** | Always-on roles | PIM-only, break glass excluded | PIM activation logs; role count reduction |
| **Exchange access from compliant devices** | 0% enforced | 100% | CA policy targeting Exchange; device compliance condition |
| **Device risk–based blocks** | None | Active | Sign-in logs: blocked due to `deviceRisk` |

---

### Policy Coverage Percentages (Lab Measurement)

| Policy | Target | Actual | Status |
|--------|--------|--------|--------|
| Block legacy authentication | 100% of apps | ___% | Measure via CA report |
| Require MFA | All users, all cloud apps | ___% | Sign-in logs |
| Device compliance for Exchange | 100% | ___% | Exchange-specific sign-ins |
| Admin PIM | All privileged roles | ___% | PIM configuration |
| Device risk block | High-risk devices | ___% | MDE + CA |

---

### Before/After Calculations

```
Legacy Auth Reduction:
  Before: X sign-ins via legacy / month
  After:  0
  Reduction: 100%

MFA Coverage:
  Before: 40% of sign-ins with MFA
  After:  100%
  Improvement: +60 percentage points

Risky User Exposure:
  Before: 30-day window to remediate
  After:  1-hour forced password change
  Exposure reduction: 99%+ (time-based)

Admin Attack Surface:
  Before: N always-on admin accounts
  After:  N roles, 0 always-on (PIM); break glass excluded
  Reduction: ~80% effective exposure (role activation required)
```

---

### Dashboard Queries (Kusto / Log Analytics)

```kusto
// MFA enforcement rate
SigninLogs
| where TimeGenerated > ago(30d)
| extend HasMFA = iff(MfaDetail != "" or MfaResult == "Succeeded", 1, 0)
| summarize Total=count(), WithMFA=sum(HasMFA) by bin(TimeGenerated, 1d)
| extend MFA_Rate = round(100.0 * WithMFA / Total, 2)

// Legacy auth attempts
SigninLogs
| where ClientAppUsed in ("Other", "Exchange ActiveSync", "IMAP", "POP3", "SMTP Auth")
   and TimeGenerated > ago(30d)
| summarize count() by ResultType, ClientAppUsed

// Device compliance blocks
SigninLogs
| where ResultType == 53003  // Blocked by CA
| where TimeGenerated > ago(7d)
| project TimeGenerated, UserPrincipalName, ConditionalAccessPolicies, DeviceDetail
```
