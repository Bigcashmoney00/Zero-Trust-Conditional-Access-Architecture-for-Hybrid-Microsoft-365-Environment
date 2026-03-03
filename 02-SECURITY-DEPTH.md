# Security Depth: Integration & Attack Simulation

## Integrations

### 1. Microsoft Defender for Endpoint Risk Score

| Integration | Purpose |
|-------------|---------|
| **Device risk signal** | MDE risk score flows to Conditional Access as `deviceRisk` |
| **Conditional Access app** | Include "Microsoft Defender for Endpoint" in CA connector |
| **Risk levels** | Low, Medium, High, Unknown → map to Block / Require MFA / Allow |
| **Real-time sync** | Device state updated as MDE detects threats |

**Implementation:** Configure device compliance policy to require MDE healthy signal; use device risk in CA policy conditions.

---

### 2. Conditional Access Based on Device Risk

| Risk Level | Action |
|------------|--------|
| High | Block access |
| Medium | Require compliant device + MFA |
| Low | Allow (with MFA) |
| Unknown | Require compliant device (assume risky until proven) |

---

### 3. Named Locations & Trusted Networks

| Location Type | Use Case |
|---------------|----------|
| **Corporate IP ranges** | Office, campus, HQ |
| **VPN egress IPs** | Remote workers on corporate VPN |
| **Trusted** | No MFA challenge for low-risk + compliant device |
| **Untrusted** | Stricter MFA, block sensitive apps if needed |

---

### 4. Sign-In Risk Policies

| Risk Level | Action |
|------------|--------|
| High | Block |
| Medium | Require MFA (or password change) |
| Low | Allow |
| Off (no signal) | Default to MFA for sensitive apps |

**Requires:** Azure AD Premium P2 / Entra ID P2 (Identity Protection)

---

## Attack Scenario Simulations

### Password Spray

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Use tool (e.g., SprayingToolkit) against tenant | Legacy auth blocked → no basic auth attempts succeed |
| 2 | Attempt modern auth with weak passwords | MFA prompted; spray fails at second factor |
| 3 | Capture sign-in logs | Filter `clientAppUsed` = Legacy; show 0 successful sign-ins |

---

### Compromised Device

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Simulate high-risk device (MDE test VM or EICAR) | MDE elevates device risk |
| 2 | Sign in from compromised device | CA blocks or requires remediation |
| 3 | Capture sign-in logs | `deviceDetail.isCompliant` / risk = High; access denied |

---

### Impossible Travel

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Sign in from Location A | Successful |
| 2 | Within minutes, sign in from Location B (impossible distance) | Identity Protection flags impossible travel |
| 3 | Sign-in risk elevated | CA requires MFA or blocks |
| 4 | Capture sign-in logs | `riskDetailDuringSignIn` = impossibleTravel |

---

## Sign-In Log Capture for Policy Enforcement

**Queries (Microsoft Graph / Log Analytics):**

```
# Legacy auth attempts (should be 0 successful)
SigninLogs | where ClientAppUsed in ("Other", "Exchange ActiveSync", "IMAP", "POP3", "SMTP Auth")
| summarize count() by ResultType

# MFA enforcement
SigninLogs | where MfaResult == "Succeeded" or MfaResult == "Required"
| summarize count() by MfaResult

# Device risk blocks
SigninLogs | where DeviceDetail.IsCompliant == false or RiskDetailDuringSignIn != ""
| project TimeGenerated, UserPrincipalName, AppDisplayName, ResultType, RiskDetailDuringSignIn
```

---

## Lab Validation Checklist

- [ ] Legacy auth blocked; sign-in logs show 0 legacy successes
- [ ] MFA required; 100% of successful sign-ins have MFA
- [ ] Device risk = High → access blocked
- [ ] Impossible travel → risk elevated, CA enforces
- [ ] Named locations used in CA policies
- [ ] PIM used for privileged roles; activation logged
