# Architecture & Diagrams

## Architecture Diagram

```mermaid
flowchart TB
    subgraph Users["Users & Devices"]
        U1[User]
        D1[Managed Device]
        D2[Unmanaged Device]
    end

    subgraph Signals["Identity Signals"]
        MFA[MFA]
        Loc[Named Locations]
        DR[Device Risk - MDE]
        SR[Sign-In Risk]
        Comp[Device Compliance]
    end

    subgraph CA["Conditional Access Engine"]
        P1[Block Legacy Auth]
        P2[Require MFA]
        P3[Device Risk Policy]
        P4[Sign-In Risk Policy]
        P5[Exchange Compliance]
        P6[Privileged Access]
    end

    subgraph PIM["Privileged Identity Mgmt"]
        PIM_Act[Role Activation]
        PIM_Time[Time-Limited]
    end

    subgraph Apps["Cloud Workloads"]
        EX[Exchange Online]
        SP[SharePoint]
        AZ[Azure]
        O365[Office 365]
    end

    U1 --> MFA
    U1 --> Loc
    D1 --> DR
    D1 --> Comp
    D2 --> DR

    MFA --> CA
    Loc --> CA
    DR --> CA
    SR --> CA
    Comp --> CA

    CA --> P1
    CA --> P2
    CA --> P3
    CA --> P4
    CA --> P5
    CA --> P6

    P6 --> PIM
    PIM --> Apps

    P1 --> Apps
    P2 --> Apps
    P3 --> Apps
    P4 --> Apps
    P5 --> EX

    style P1 fill:#ff6b6b
    style P2 fill:#4ecdc4
    style P5 fill:#4ecdc4
    style P6 fill:#ffe66d
```

---

## Policy Matrix Table

| Policy Name | Users | Cloud Apps | Conditions | Grant | Priority |
|-------------|-------|------------|------------|-------|----------|
| **Block Legacy Authentication** | All | All | Client app = Legacy (Exchange ActiveSync, IMAP, POP, SMTP, Other) | Block | 1 |
| **Require MFA for All** | All | All | (none) | Grant MFA | 2 |
| **Block High Device Risk** | All | All | Device risk = High | Block | 3 |
| **Require Compliant Device for Exchange** | All | Exchange Online | Device compliance = false | Block | 4 |
| **Block High Sign-In Risk** | All | All | Sign-in risk = High | Block | 5 |
| **Privileged Access – PIM + CA** | Privileged roles | Admin portals, Azure, etc. | Require MFA + compliant device + approved location | Grant | 6 |
| **Corporate Network Only (optional)** | All | Sensitive apps | Location not in trusted | Block | 7 |

---

## Enforcement Flow Diagram

```mermaid
flowchart TD
    A[Sign-In Request] --> B{Legacy Auth?}
    B -->|Yes| C[BLOCK]
    B -->|No| D{MFA?}
    D -->|No| E[Require MFA]
    E --> F{MFA Complete?}
    F -->|No| C
    F -->|Yes| G{Device Risk?}
    D -->|Yes| G
    G -->|High| C
    G -->|Medium/Low/Unknown| H{Target App?}
    H -->|Exchange| I{Compliant Device?}
    I -->|No| C
    I -->|Yes| J{Sign-In Risk?}
    H -->|Other| J
    J -->|High| C
    J -->|Medium| E
    J -->|Low| K{Privileged Role?}
    K -->|Yes| L{PIM Active?}
    L -->|No| M[Block - Activate via PIM]
    L -->|Yes| N[ALLOW]
    K -->|No| N
```

---

## Before & After Access Model

### Before (Trust-by-Default)

```mermaid
flowchart LR
    U[User] -->|Any client| A[Azure AD]
    A -->|Basic auth OK| EX[Exchange]
    A -->|No MFA required| O365[Office 365]
    A -->|No device check| AZ[Azure]
    
    style A fill:#ffcccc
```

**Model:** User + password = access. No device or risk awareness.

---

### After (Zero Trust)

```mermaid
flowchart LR
    U[User] --> A[Azure AD]
    A --> CA[Conditional Access]
    CA -->|Legacy?| B[BLOCK]
    CA -->|MFA?| M[MFA Challenge]
    CA -->|Device Risk?| D[Device Check]
    CA -->|Sign-In Risk?| R[Risk Check]
    M --> OK[ALLOW]
    D --> OK
    R --> OK
    OK --> EX[Exchange]
    OK --> O365[Office 365]
    OK --> AZ[Azure]
    
    style CA fill:#cce5ff
    style B fill:#ff6b6b
```

**Model:** Every request evaluated for user, device, location, and risk before grant.
