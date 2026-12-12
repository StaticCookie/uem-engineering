# iOS/iPadOS Configuration, DDM & JIT Registration

## What & Why
Completes the modern Apple ADE corporate baseline by configuring **Just-in-Time (JIT) registration** via Settings Catalog (avoiding frozen legacy templates), separating OS-level **DLP** from **Declarative Device Management (DDM)** policies, and migrating deprecated MDM Siri and Apple Intelligence restrictions to modern DDM declarations.

### Policy Architecture Overview
| Policy Name | Engine / Category | Purpose |
| --- | --- | --- |
| `CFG-iOS-Corp-SSO-JIT` | Settings catalog → Extensible SSO | Entra Enterprise SSO plug-in + JIT device registration |
| `DDM-iOS-Corp-Updates` | Settings catalog → DDM Software Update | Autonomous OS update enforcement |
| `DDM-iOS-Corp-Passcode` | Settings catalog → DDM Passcode | Device passcode strength & wipe thresholds |
| `DDM-iOS-Corp-AI-Siri` | Settings catalog → DDM Siri, Intelligence & External AI | Lock-screen Siri, Apple Intelligence, and third-party AI DLP |
| `CFG-iOS-Corp-DLP` | Settings catalog → Restrictions | Remaining active OS-level data boundaries (Managed Open-In, AirDrop, iCloud) |
| `CFG-iOS-Corp-WiFi-PSK` | Templates → Wi-Fi (`Basic`) | Zero-touch WPA2/WPA3-PSK corporate/lab wireless profile |
| `CFG-iOS-Corp-WebFilter` | Settings catalog → Web Content Filter | Supervised built-in WebKit content filtering and domain deny list |
| `CFG-iOS-Corp-Restrictions` | Settings catalog → Restrictions | General Supervised OS/hardware lockdowns (Erase All, USB, TLS, Diagnostics) |


---

## Configuration

### 1. `CFG-iOS-Corp-SSO-JIT` — Just-in-Time (JIT) Registration
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Authentication → Extensible Single Sign On (SSO)`  
**Companion App:** `Microsoft Authenticator` assigned as **Required** (`Apps → All Apps`)

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Extension Identifier** | `com.microsoft.azureauthenticator.ssoextension` | Points Apple's SSO framework to the Microsoft Authenticator broker |
| **Type** | `Redirect` | Required mode for Entra ID OAuth/OIDC flows |
| **URLs** | `https://login.microsoftonline.com`<br>`https://login.microsoft.com`<br>`https://sts.windows.net` | Entra ID login endpoints intercepted by the SSO plug-in |
| **Extension Data: `device_registration`** | String \| `{{DEVICEREGISTRATION}}` | Triggers in-app JIT Entra ID device registration |
| **Extension Data: `browser_sso_interaction_enabled`** | Integer \| `1` | Enables SSO across Safari and non-MSAL webviews |
| **Extension Data: `disable_explicit_app_prompt`** | Integer \| `1` | Suppresses redundant sign-in prompts |
| **Extension Data: `AppPrefixAllowList`** | String \| `com.apple.` | Extends SSO to built-in Apple apps (trailing dot enforces exact namespace prefix) |

### 2. `DDM-iOS-Corp-Updates` — Managed Software Updates
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Declarative Device Management → Software Update Enforce Latest` *(or `Software Update`)*

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Enforcement Model** | `Enforce Latest` | Replaces deprecated legacy MDM iOS update policies |
| **Delay in Days** *(if Enforce Latest)* | `2` | Enforces latest iOS release X days after Apple publication |
| **Install Time** *(if Enforce Latest)* | `20:00` | Local 24-hour enforcement window (leading zero required) |

### 3. `DDM-iOS-Corp-Passcode` — Device Passcode Policy
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Declarative Device Management → Passcode`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Minimum Length** | `6` | Enforces baseline passcode strength autonomously via DDM |
| **Require Complex / Alphanumeric** | `True` | TBA |
| **Maximum Failed Attempts** | `10` | Wipes supervised device after repeated brute-force attempts |

### 4. `DDM-iOS-Corp-AI-Siri` — Siri, Apple Intelligence & External AI Controls
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Declarative Device Management`

| Subcategory | Key Settings | Configured Value | Why |
| --- | --- | --- | --- |
| **Siri Settings** | `Enabled` | `True` | Allows basic Siri while unlocked |
| **Siri Settings** | `Allow While Locked`, `Allow Siri AI`, `Allow User Generated Content` | `False` | Blocks lock-screen data exposure and cloud/web AI queries |
| **External Intelligence Settings** | `Enabled`, `Allow Sign In` | `False` | Blocks corporate data routing to third-party cloud AI (e.g., ChatGPT) |
| **Intelligence Settings** | `Allow Writing Tools`, `Allow Genmoji`, `Allow Image Playground`, `Allow Image Wand`, `Allow Visual Intelligence`, `Allow Apple Intelligence Report`, `Allow Personalized Handwriting Results` | `False` | Standardizes corporate generative AI lockdown |
| **Intelligence Settings → Apps** | `Calendar (Natural Language Editing)`, `Mail (Smart Replies, Summary)`, `Notes (Transcription, Summary)`, `Safari (Summary)` | `False` | Prevents automated summarization/processing across native apps |
| **Intelligence Settings → On-Device** | `Force On Device Only Dictation`, `Force On Device Only Translation` | `True` | Forces local-only audio and translation processing (`Force` keys use `True` to restrict) |

### 5. `CFG-iOS-Corp-DLP` — OS-Level Data Loss Prevention
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Restrictions`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Allow Open From Managed To Unmanaged** | `False` | Prevents managed apps from passing corporate files to personal apps |
| **Force AirDrop Unmanaged** | `True` | Treats AirDrop as an unmanaged destination to block corporate file transfers |
| **Allow Cloud Backup** *(Supervised)* | `False` | Blocks full device backups to personal iCloud |
| **Allow Cloud Document Sync** *(Supervised)* | `False` | Blocks iCloud Drive document sync |
| **Allow Managed Apps Cloud Sync** | `False` | Prevents Intune-managed apps from syncing data to personal iCloud |


### 6. `CFG-iOS-Corp-WiFi-PSK` — Corporate/Lab Wi-Fi (PSK)
**Path:** `Devices → Manage devices → Configuration → Templates → Wi-Fi`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Wi-Fi Type** | `Basic` | Pre-shared key wireless profile for lab and onboarding networks |
| **SSID / Network Name** | `<Lab-SSID>` *(sanitized)* | Target wireless network |
| **Connect Automatically** | `Enable` | Auto-joins without user interaction |
| **Security Type** | `WPA/WPA2 Personal` *(or `WPA3`)* | Standard PSK wireless encryption |
| **Disable MAC Address Randomization** | `Enable` | Keeps device MAC consistent for DHCP and network visibility |

### 7. `CFG-iOS-Corp-WebFilter` — Built-In Web Content Filtering
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Web Content Filter`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Filter Type** | `BuiltIn` | Native iOS Supervised WebKit content filtering without a third-party VPN proxy |
| **Auto Filter Enabled** | `True` | Automatically blocks adult and known malicious sites |
| **Deny List URLs** | `<e.g., https://example.com>` | Explicitly blocks specified domains across Safari and WebKit browsers |
| **Permit List URLs** | `<Optional>` | Overrides Auto Filter false positives if required |

### 8. `CFG-iOS-Corp-Restrictions` — Supervised Device Restrictions
**Path:** `Devices → Manage devices → Configuration → Settings catalog → Restrictions`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Allow Untrusted TLS Prompt** *(Supervised)* | `False` | Stops users from manually trusting rogue or self-signed certificates |
| **Allow Diagnostic Submission** *(Supervised)* | `False` | Blocks automatic diagnostic/analytics telemetry uploads to Apple |
| **Allow USB Restricted Mode** | `True` | Locks Lightning/USB-C data connections after 1 hour of device lock |

---

## Gotchas & Troubleshooting
- **Settings Catalog vs. Legacy Templates:** Microsoft's `Device features` template is frozen, so `CFG-iOS-Corp-SSO-JIT` was built in Settings Catalog instead. Never assign both to the same device—Apple only permits one Extensible SSO payload per device (assigning both fails with error `10002`).
- **JIT syntax traps:** Avoid trailing spaces in `device_registration` or `{{DEVICEREGISTRATION}}`, and never add Microsoft apps to SSO bundle allow lists. Keep the trailing dot on `com.apple.` so `AppPrefixAllowList` matches Apple's exact namespace.
- **Inverted `Force` key logic:** In DDM Intelligence Settings, `Force On Device Only Dictation` and `Force On Device Only Translation` must be set to **`True`** (not `False`) to restrict cloud processing. Leave unused `Force` keys unconfigured rather than setting them to `False`.
- **Deprecated MDM Restrictions → DDM (iOS 26.4+ / OS 27):** Siri lock-screen and Apple Intelligence keys in legacy MDM `Restrictions` are deprecated in favor of DDM (`26.4+` supervised devices; keys like `Allow Siri AI` and `Allow Visual Intelligence` require OS 27+). For mixed fleets with older OS versions, scope a temporary legacy Restrictions profile with an Intune Assignment Filter for OS versions `< 26.4`.
- **Modular DLP separation:** Keeping DLP isolated from Passcode ensures future user exceptions (e.g., iCloud or Siri) never weaken device passcode enforcement.

## Documentation*
<img width="912" height="454" alt="image" src="https://github.com/user-attachments/assets/7d0f920e-6879-40ad-9577-27154bea9a27" />

<img width="577" height="717" alt="image" src="https://github.com/user-attachments/assets/f29d7ca7-1193-4e93-88ac-c055d65726c6" />
<img width="577" height="717" alt="image" src="https://github.com/user-attachments/assets/6ede2864-3e83-4000-b32d-80acd41b4fec" />
<img width="577" height="717" alt="image" src="https://github.com/user-attachments/assets/f7120f8e-6238-4dcc-8e53-d03d10897844" />
<img width="577" height="717" alt="image" src="https://github.com/user-attachments/assets/f759c701-eb98-4560-81be-650bd6a85dc7" />
<img width="577" height="717" alt="image" src="https://github.com/user-attachments/assets/62576f40-9b4a-491e-8446-cb27ee40dbf7" />
