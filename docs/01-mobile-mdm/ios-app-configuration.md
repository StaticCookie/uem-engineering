# iOS/iPadOS App Configuration Policies (ACP)

## What & Why
Controls application-level account restrictions and enterprise UX defaults across **Microsoft Outlook**, **Microsoft Teams**, and **Microsoft Edge** on iOS/iPadOS by splitting configuration cleanly across Intune's two App Configuration channels:
- **Managed Devices (MDM channel):** Enforces **Organization Allowed Accounts Mode** (`IntuneMAMAllowedAccountsOnly` + `IntuneMAMUPN`) and zero-touch Modern Auth account setup on Supervised ADE devices—preventing users from adding personal accounts into corporate apps.
- **Managed Apps (MAM channel):** Pushes general app settings (Outlook MailTips/Focused Inbox, Edge Managed Bookmarks, and disabled browser features) through the Intune App SDK across both corporate ADE and unenrolled BYOD devices.

### Channel Architecture Overview
| Policy Name | Channel | Target App | Scope | Purpose |
| --- | --- | --- | --- | --- |
| `ACP-iOS-MDM-Outlook-OrgOnly` | Managed devices (MDM) | Microsoft Outlook | Corporate ADE | Auto-configures Modern Auth profile and locks app to corporate UPN only |
| `ACP-iOS-MDM-Teams-OrgOnly` | Managed devices (MDM) | Microsoft Teams | Corporate ADE | Restricts Teams sign-in exclusively to the enrolled user's corporate UPN |
| `ACP-iOS-MDM-Edge-OrgOnly` | Managed devices (MDM) | Microsoft Edge | Corporate ADE | Locks Edge profile sign-in to the single corporate account |
| `ACP-iOS-MAM-Outlook-Settings` | Managed apps (MAM) | Microsoft Outlook | Corp ADE + BYOD | Standardizes Outlook UX, External MailTips, and contact sync |
| `ACP-iOS-MAM-Edge-Settings` | Managed apps (MAM) | Microsoft Edge | Corp ADE + BYOD | Deploys Managed Bookmarks and disables InPrivate / password saving |

---

## Configuration

### 1. `ACP-iOS-MDM-Outlook-OrgOnly` — Outlook Account Setup & Lockdown (MDM)
**Path:** `Apps → Configuration → Create → Managed devices → iOS/iPadOS → Targeted app: Microsoft Outlook`

| Setting (Configuration Designer) | Configured Value | Why |
| --- | --- | --- |
| **Configure email account settings** | `Yes` | Enables automated Exchange Online profile provisioning |
| **Authentication type** | `Modern authentication` | Required for Entra ID / Microsoft 365 accounts |
| **Username attribute from Microsoft Entra ID** | `User Principal Name` | Resolves `{{userprincipalname}}` automatically per user |
| **Email address attribute from Microsoft Entra ID** | `Primary SMTP Address` | Resolves `{{mail}}` automatically per user |
| **Allow only work or school accounts** | `Require` | Blocks adding personal Gmail/iCloud/Outlook.com accounts on corporate devices |
| **Assignment** | `SG-M365-App-Assignment` | Assigned to corporate ADE users receiving MDM-deployed Outlook |

### 2. `ACP-iOS-MDM-Teams-OrgOnly` & `ACP-iOS-MDM-Edge-OrgOnly` — Org-Account Lockdowns (MDM)
**Path:** `Apps → Configuration → Create → Managed devices → iOS/iPadOS → Targeted app: Microsoft Teams / Microsoft Edge`  
*(Create one separate policy per targeted app using **Use configuration designer**.)*

| Configuration Key *(Case-Sensitive)* | Value Type | Configuration Value | Why |
| --- | --- | --- | --- |
| **`IntuneMAMAllowedAccountsOnly`** | `String` | `Enabled` | Permits sign-in exclusively for the account specified in `IntuneMAMUPN` |
| **`IntuneMAMUPN`** | `String` | `{{userprincipalname}}` | Dynamically injects the enrolled user's Entra UPN token |
| **Assignment** | — | `SG-M365-App-Assignment` | Scoped to corporate ADE users with MDM-deployed Teams and Edge |

### 3. `ACP-iOS-MAM-Outlook-Settings` — Outlook General Settings (MAM)
**Path:** `Apps → Configuration → Create → Managed apps → Public apps: Microsoft Outlook (iOS)`

| Setting (Outlook Configuration Settings) | Configured Value | Why |
| --- | --- | --- |
| **External recipients MailTip** | `On` | Alerts users before sending email outside the organization |
| **Save Contacts** | `Block` | Controls native iOS Contacts export in line with DLP standards |
| **Block external images** | `On` | Mitigates tracking pixels in HTML emails |
| **Assignment** | `SG-Mobile-All-Users` | Applies across both corporate ADE and unenrolled BYOD users |

### 4. `ACP-iOS-MAM-Edge-Settings` — Edge Bookmarks & Feature Lockdown (MAM)
**Path:** `Apps → Configuration → Create → Managed apps → Public apps: Microsoft Edge (iOS)`

| Section / Key | Configured Value | Why |
| --- | --- | --- |
| **Edge Configuration → Managed bookmarks** | `<M365 Portal \| https://m365.cloud.microsoft>` | Pushes standard corporate shortcuts to the Edge favorites bar |
| **General Config: `com.microsoft.intune.mam.managedbrowser.disabledFeatures`** | `inprivate\|password\|autofill\|weather` | Disables InPrivate browsing, unmanaged credential storage, and NTP clutter *(pipe-delimited)* |
| **Assignment** | `SG-Mobile-All-Users` | Applies across both corporate ADE and unenrolled BYOD users |

---

## Gotchas & Troubleshooting
- **DDM-managed apps do not support MDM App Configuration Policies:** Intune's `Managed devices` ACP channel only works with **legacy MDM-managed apps** (VPP/Store). Apps like Outlook, Teams, and Edge that require `IntuneMAMUPN` / `IntuneMAMAllowedAccountsOnly` must remain on legacy MDM VPP rather than DDM VPP until Microsoft adds DDM app-config support.
- **User-installed App Store apps ignore MDM ACP:** If a user manually installs Outlook, Teams, or Edge from the public App Store instead of Intune deploying it, `Managed devices` policies never apply (on unsupervised devices, iOS must prompt the user to let Intune take over app management first).
- **Exact key casing & token syntax:** Configuration keys are strictly case-sensitive (`IntuneMAMAllowedAccountsOnly`, `IntuneMAMUPN`), and double curly braces (`{{userprincipalname}}`) are reserved exclusively for Intune tokens.
- **No conflict tiebreaker:** Assigning two App Configuration Policies containing the same key with different values to the same user produces unpredictable conflicts. Maintain **one MDM policy and one MAM policy per app per user**.
- **Check-in latency:** Managed Apps (MAM) policies check in every **30 minutes** when paired with an active App Protection Policy (or every **12 hours** without one), and setting updates can take up to 8 hours to surface—signing out and back into the app forces an immediate refresh.
- **Where to verify failures:** Check `Devices → All devices → [Device] → App configuration` (MDM), `Apps → Configuration → [Policy] → App configuration status` (MAM), and `about:intunehelp` inside Microsoft Edge (`View Intune App Status` or `IntuneMAMDiagnostics.txt` → search `AppConfig`).

## Proof *(Optional)*
- *(Drop 1–2 tightly cropped, redacted screenshots: `Devices → [Device] → App configuration` showing `Succeeded` for the three MDM policies, Outlook blocking personal account addition, or `about:intunehelp` displaying the applied `AppConfig` payload—blur UPNs, Tenant IDs, and Device IDs.)*
