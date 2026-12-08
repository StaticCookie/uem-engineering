# Apple Token Setup & Configuration

## What & Why
Establishes the three foundational trust integrations between Apple Business Manager (ABM) and Microsoft Intune required for corporate Supervised Apple device management: **APNs** enables MDM command communication for all Apple devices, **ADE** syncs corporate serials for zero-touch Supervised enrollment, and **VPP** syncs device-based app licenses for silent deployment without requiring a user Apple Account.

### Token Architecture Overview
| Component | File Exchange | Intune Portal Path | Renewal Cycle |
| --- | --- | --- | --- |
| **Apple MDM Push Certificate (APNs)** | `.csr` → `.pem` | `Devices → Device onboarding → Enrollment → Apple → Apple MDM Push Certificate` | Every **365 days** *(30-day grace)* |
| **Enrollment Program Token (ADE)** | `.pem` → `.p7m` | `Devices → Device onboarding → Enrollment → Apple mobile → Enrollment program tokens` | Every **365 days** |
| **Apps and Books Token (VPP)** | `.vpptoken` | `Tenant administration → Connectors and tokens → Apple VPP tokens` | Every **365 days** |

---

## Configuration

### 1. Apple MDM Push Certificate (APNs)
**Path:** `Devices → Device onboarding → Enrollment → Apple → Apple MDM Push Certificate`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Apple Account** | `<e.g., apple-mdm-lab@contoso.com>` *(shared corporate mailbox)* | Tied permanently to certificate UID; personal accounts cause fleet outages if staff leave |
| **CSR / Signed Cert** | Intune `.csr` → Apple Push Certificates Portal `.pem` | Establishes trusted APNs push channel for iOS/iPadOS and macOS |
| **Renewal Tracking** | Calendar / Graph alert at **60 / 30 / 14 days** | Prevents silent management loss past the 30-day grace window |

### 2. ABM Enrollment Program Token (ADE)
**Path:** `Devices → Device onboarding → Enrollment → Apple mobile → Enrollment program tokens`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Public Key / Server Token** | Intune `.pem` → ABM `.p7m` | Authenticates corporate serial sync for zero-touch Supervised onboarding |
| **Default Enrollment Policy** | `ADE-iOS-Corp-Standard` | Prevents immediate Setup Assistant failure on newly synced, unassigned serials |

### 3. Apple VPP / Apps and Books Token
**Path:** `Tenant administration → Connectors and tokens → Apple VPP tokens`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Token Name** | `Brents AD` | Maps clearly to its dedicated ABM Location |
| **ABM Location** | Dedicated Location per Intune tenant *(never shared)* | Avoids cross-tenant license hijacking between Lab and Prod |
| **Country / Region** | `Australia` | Matches App Store regional availability |
| **Type of VPP Account** | `Business` *(ABM)* | Matches Apple Business Manager tenant type |
| **Automatic App Updates** | `Yes` | Keeps VPP-deployed apps patched silently without user prompts |
| **Grant Permission (Data Share)** | `Yes` | Required for Intune to sync licenses with Apple |

---

## Gotchas & Troubleshooting
- **APNs wrong Apple Account / UID mismatch:** Always click **Renew** (never *Create a Certificate*) in the Apple Push Certificates Portal under the **exact same Apple Account**. Verify the certificate's unique `Topic` GUID on an enrolled iPhone under `Settings → General → VPN & Device Management → Management Profile → More Details` before renewing if multiple certs exist.
- **VPP single-MDM rule:** Uploading the same `.vpptoken` into two MDM tenants breaks app sync on the first tenant. Always create a separate **Location** inside ABM for lab/dev tenants.
- **ABM initial device sync delay:** Automatic sync between ABM and Intune can take up to 12 hours—run a manual sync under `Enrollment program tokens → [Token] → Devices → Sync` after assigning serials in ABM.
- **ADE Default Policy guardrail:** Never leave an active ADE token without a Default Policy assigned, or newly purchased devices will fail immediately during Setup Assistant before an admin manually assigns them.
- **ABM Terms & Conditions lock:** When Apple updates ABM Terms & Conditions, ADE and VPP token sync silently stops until an ABM Administrator signs into ABM and accepts the updated terms.

## Proof *(Optional)*
- *(Drop 1–2 tightly cropped, redacted screenshots showing **Active** status and 365-day expiry dates for APNs, ADE, and VPP—blur Apple Accounts, Organization names, and token/topic UIDs.)*

