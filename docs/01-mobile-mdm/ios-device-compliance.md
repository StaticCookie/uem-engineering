# iOS/iPadOS Device Compliance & JIT Remediation

## What & Why
Connects Intune device posture directly to Microsoft Entra ID Zero Trust access decisions. Pairs a hardened iOS compliance baseline (`CMP-iOS-Corp-Baseline`) with Entra Conditional Access (`CA001-iOS-RequireCompliantDevice`) and **Just-in-Time (JIT) compliance remediation**—allowing users on noncompliant devices to view and resolve compliance issues inside an embedded Web Company Portal sheet without deploying the native Company Portal app.

---

## Configuration

### 1. Tenant-Wide Compliance Policy Settings
**Path:** `Devices → Manage devices → Compliance → Compliance policy settings`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Mark devices with no compliance policy assigned as** | `Not compliant` | Enforces Zero Trust default-deny; Intune defaults to `Compliant` out of the box |
| **Enhanced jailbreak detection** | `Enabled` | Improves jailbreak posture reporting alongside compliance rules |
| **Compliance status validity period (days)** | `30` | Marks stale/offline devices noncompliant after 30 days without check-in |

### 2. `CMP-iOS-Corp-Baseline` — iOS/iPadOS Compliance Policy
**Path:** `Devices → Manage devices → Compliance → Create policy → iOS/iPadOS`

| Category | Setting | Configured Value | Why |
| --- | --- | --- | --- |
| **Device Health** | **Jailbroken devices** | `Block` | Immediately flags compromised/jailbroken endpoints |
| **Device Properties** | **Minimum OS version** | `26` | Enforces supported security patch floor aligned with DDM update policy, DDM handles minor device updates. Create a serpate policy for unsupervised devices if fleet includes BYOD / Unsupervised devices.|
| **System Security** | **Require a password to unlock mobile devices** | `Require` | Confirms device encryption is active *(detailed passcode rules stay in `DDM-iOS-Corp-Passcode` to avoid conflicts)* |
| **Device Security** | **Defender for Endpoint machine risk score** | `Low` | Optional threat-based compliance if MDE mobile is onboarded |
| **Actions for Noncompliance** | **Mark device noncompliant** | `Immediately` | Triggers Conditional Access enforcement cleanly after grace window |
| **Assignment** | **Included Group** | `SG-Devices-iOS-ADE-Corp` | Targets corporate ADE fleet |

### 3. `CA001-iOS-RequireCompliantDevice` — Entra Conditional Access
**Path:** `Microsoft Entra admin center → Protection → Conditional Access → Policies`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Users (Include)** | `All Users` | Apply CA to all users |
| **Users (Exclude)** | `Exclude_CA` | Prevents administrative tenant lockout, Can assign Super Admin groups as child |
| **Target resources** | `Office 365` | Protects Exchange Online, SharePoint, and Teams without breaking enrollment flows |
| **Conditions -> Device platforms** | Include: `iOS` | Isolates mobile compliance enforcement from Windows/macOS rollout |
| **Grant** | `Require device to be marked as compliant` | Blocks corporate M365 access whenever Intune flips device posture to Not compliant |
| **Enable policy** | `Report-only` → `On` | Validates sign-in impact in Entra logs prior to enforcement |

---

## Common Issues & Troubleshooting
- **Avoid DDM vs. Compliance passcode conflicts:** On iOS/iPadOS, configuring granular passcode rules (length, complexity, expiration) inside a Compliance Policy actually pushes an MDM passcode payload to the device. Keep `DDM-iOS-Corp-Passcode` as the authoritative source and only enforce `Require a password to unlock mobile devices = Require` in Compliance (or keep values strictly identical) to prevent conflicting prompts.
- **No separate toggle for JIT compliance remediation:** JIT remediation activates automatically across all iOS/iPadOS enrollment types when `CFG-iOS-Corp-SSO-JIT` (Entra SSO app extension + Microsoft Authenticator `6.8.13+`), an assigned iOS Compliance Policy, and a `Require compliant device` Conditional Access policy are all active.
- **Push notifications vs. email actions:** Adding *Send push notification to end user* in Actions for noncompliance requires the native **Company Portal** app. In a JIT-first fleet without Company Portal, rely on **Send email to end user** plus the embedded JIT Web Company Portal sheet.
- **Unassigned device loophole:** Leaving the tenant-wide setting *Mark devices with no compliance policy assigned as* at its default (`Compliant`) lets untargeted devices pass Conditional Access compliance checks. Always flip it to `Not compliant`.
- **Where to verify failures:** Check `Entra ID → Sign-in logs → Conditional Access tab` (confirm `Device Info` shows `Compliant = Yes/No` and `Managed = Yes`) and `Devices → iOS/iPadOS → [Device] → Device compliance` for per-setting evaluation state.

## Evidence
TBA
