# Zero Trust Conditional Access: Before & After State

## Before State

| Control | State | Risk |
|---------|-------|------|
| **Legacy Authentication** | Basic auth enabled | Credential theft, password spraying, no MFA bypass |
| **Device Compliance** | No enforcement | Compromised/unmanaged devices access resources |
| **Admin Accounts** | Password-only protection | Privileged accounts highly vulnerable |
| **MFA** | Optional or partial | Weak second factor or none for many users |
| **Conditional Access** | Minimal or absent | No context-aware access decisions |
| **Privileged Access** | Always-on, no elevation | Lateral movement, over-provisioned admins |

---

## After State

| Control | State | Outcome |
|---------|-------|---------|
| **Legacy Authentication** | 100% blocked | All auth flows require modern auth |
| **Device Compliance** | Enforced for Exchange | Only compliant devices access mail |
| **Admin Accounts** | PIM + Conditional Access | Just-in-time, context-aware elevation |
| **MFA** | 100% enforced | All access requires MFA |
| **Conditional Access** | Zero Trust framework | Device risk, sign-in risk, location-aware |
| **Privileged Access** | PIM + break glass | Reduced admin attack surface |

---

## Transformation Summary

```
BEFORE: Open perimeter, trust-by-default
AFTER:  Verify explicitly, assume breach
```
