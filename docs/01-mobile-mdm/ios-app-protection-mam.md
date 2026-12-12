# iOS/iPadOS App Protection Policies (MAM)

## What & Why
Enforces application-level Data Loss Prevention (DLP), biometric/PIN access controls, branch-specific OS patch floors, and Selective Wipe on corporate Microsoft 365 data—protecting unenrolled **BYOD** iPhones without requiring full MDM enrollment while complementing OS-level MDM DLP (`CFG-iOS-Corp-DLP`) on Supervised ADE devices.

Splitting App Protection into **N (`iOS 27`)** and **N-1 (`iOS 26`)** policies using Managed Apps assignment filters allows independent point-release patching across both active Apple OS branches without locking out patched N-1 devices or leaving version gaps.

---

## Configuration

### 1. Managed Apps Assignment Filters & Branch Split (N / N-1 Patching)
**Filter Path:** `Tenant administration → Assignment filters → Create → Managed apps`  
**Policy Path:** `Apps → Protection → Create → iOS/iPadOS`

| Policy Name | Filter & Assignment Mode | Filter Rule | Min OS Version (`Warn` / `Block`) | Why |
| --- | --- | --- | --- | --- |
| **`MAM-iOS-BYOD-M365-OS26`** | **Include** `FLT-iOS-MAM-OS26` | `(app.osVersion -startsWith "26")` | `<e.g., 26.6>` → `Warn`<br>`<e.g., 26.4>` → `Block access` | Enforces tight point-release patching on the supported N-1 branch |
| **`MAM-iOS-BYOD-M365-OS27`** *(Current & Catch-All)* | **Exclude** `FLT-iOS-MAM-OS26` | *(All other iOS versions)* | `<e.g., 27.2>` → `Warn`<br>`<e.g., 27.0>` → `Block access` | Enforces N branch patching, cleanly blocks unsupported `<26.0` devices, and prevents day-one lockouts when `iOS 28.0` launches |

*(Optional: If intentionally blocking unapproved major beta releases like `iOS 28`, assign `FLT-iOS-MAM-OS27` `(app.osVersion -startsWith "27")` as an explicit **Include** and add a third catch-all block policy for `(app.osVersion -notStartsWith "26") and (app.osVersion -notStartsWith "27")`.)*

### 2. Shared App Protection Settings (`MAM-iOS-BYOD-M365-OS26` & `OS27`)
**Path:** `Apps → Protection → Create → iOS/iPadOS`

| Section | Setting | Configured Value | Why |
| --- | --- | --- | --- |
| **Apps** | **Target to apps on all device types** | `No` → Device types: `Unmanaged` | Isolates stricter BYOD PIN and OS rules from Supervised ADE devices already governed by `DDM-iOS-Corp-Passcode` |
| **Apps** | **Public apps** | `Outlook`, `Teams`, `Edge`, `OneDrive`, `Word`, `Excel`, `PowerPoint` | Core Intune-SDK Microsoft 365 apps |
| **Data protection** | **Backup org data to iTunes and iCloud backups** | `Block` | Prevents corporate app data backing up to personal iCloud |
| **Data protection** | **Send org data to other apps** | `Policy managed apps` | Blocks unmanaged share sheets *and* disables **Apple Intelligence Writing Tools & Genmoji** inside work apps |
| **Data protection** | **Save copies of org data** | `Block` *(Allow: `OneDrive for Business`, `SharePoint`)* | Keeps corporate attachments inside managed cloud storage |
| **Data protection** | **Transfer telecommunication data to** | `Policy managed apps` *(or `Specific dialer`)* | Prevents leaking corporate phone numbers if required |
| **Data protection** | **Receive data from other apps** | `Policy managed apps` *(or `All apps`)* | Controls inbound file sharing into work apps |
| **Data protection** | **Open data into Org documents** | `Block` | Prevents unmanaged apps from injecting files into M365 apps |
| **Data protection** | **Restrict cut, copy, and paste between other apps** | `Policy managed apps with paste in` *(or `Policy managed apps`)* | Blocks copying work data into native Notes/personal messaging apps |
| **Data protection** | **Third party keyboards** | `Block` | Prevents untrusted keyboards from logging corporate text |
| **Data protection** | **Org data notifications** | `Block org data` | Hides lock-screen previews and blocks **Apple Intelligence notification summaries** |
| **Data protection** | **Print org data** | `Block` | Prevents AirPrint exfiltration of corporate documents |
| **Access requirements** | **PIN for access** | `Require` *(Numeric, Min length: `6`, Simple PIN: `Block`)* | Protects work data independently of personal device passcodes |
| **Access requirements** | **Face ID / Touch ID instead of PIN** | `Allow` *(Override PIN after `30` min)* | Balances security with frictionless daily unlock |
| **Access requirements** | **Recheck access requirements after (minutes)** | `30` | Re-validates access after inactivity |
| **Conditional launch** | **Max PIN attempts** | `5` → `Reset PIN` | Forces Entra re-authentication on brute-force attempts |
| **Conditional launch** | **Offline grace period** | `720` min → `Block access` / `90` days → `Wipe data` | Automatically purges stale offline corporate data |
| **Conditional launch** | **Jailbroken/rooted devices** | `Block access` | Blocks corporate data access on compromised BYOD phones |
| **Conditional launch** | **Min OS version** | Configured per branch table above *(Warn > Block)* | Gives BYOD users an update runway before hard blocking outdated OS versions |
| **Assignments** | **Included Group** | `<e.g., SG-Users-Pilot-iOS-BYOD>` | Scoped rollout paired with Managed Apps filter |

### 3. Break-Glass Exclusion Group (`SG-Users-CA-Exclude-BreakGlass`)
**Path:** `Microsoft Entra admin center → Identity → Groups → All groups → New group`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Group type / Membership** | `Security` / `Assigned` | Static cloud-only membership prevents dynamic rule misfires |
| **Group name** | `SG-Users-CA-Exclude-BreakGlass` | Standard `SG-<Object>-<Scope>-<Purpose>` CA exclusion naming |
| **Microsoft Entra roles can be assigned** | `Yes` *(must be set at creation)* | Restricts group edits to Global Admin / Privileged Role Admin so lower-privileged admins cannot bypass CA |
| **Members** | Two cloud-only emergency access accounts | Secured with phishing-resistant MFA and excluded from all CA policies |

### 4. BYOD Conditional Access (`CA002-iOS-BYOD-RequireAppProtection`)
**Path:** `Microsoft Entra admin center → Protection → Conditional Access → Policies`

| Setting | Configured Value | Why |
| --- | --- | --- |
| **Users (Include)** | `<e.g., SG-Users-Pilot-iOS-BYOD>` | Targets pilot BYOD users |
| **Users (Exclude)** | `SG-Users-CA-Exclude-BreakGlass` | Prevents administrative tenant lockout |
| **Target resources** | `Office 365` | Protects Exchange Online, SharePoint, and Teams |
| **Conditions → Device platforms** | Include: `iOS` | Isolates iOS mobile enforcement |
| **Conditions → Client apps** | `Mobile apps and desktop clients` | Targets native mobile apps and blocks unmanaged Apple Mail |
| **Grant** | `Require app protection policy` *(or `Require compliant device` **OR** `Require app protection policy` for dual-device users)* | Enforces active Intune MAM before issuing tokens (replaces deprecated `Require approved client app`) |
| **Enable policy** | `On` *(Pilot group)* | `Report-only` logs false failures for MAM grant controls (see Gotchas) |

### 5. Selective Wipe vs. Device Retire Behavior
**Path:** `Apps → Monitor → App selective wipe → Create wipe request`

| Action | Scope | Impact on User Data | Use Case |
| --- | --- | --- | --- |
| **App Selective Wipe (MAM)** | Work account data inside Intune-SDK apps only | Zero impact on personal apps, photos, or OS settings | Offboarding BYOD users or revoking work access on personal iPhones |
| **Device Retire (MDM)** | Removes Intune MDM profile + managed apps/profiles | Leaves personal data intact on enrolled devices | Retiring MDM-enrolled corporate or BYOD devices |
| **Device Wipe (MDM)** | Full factory reset of iPhone | Erases everything | Lost or stolen corporate Supervised ADE devices |

---

## Gotchas & Troubleshooting
- **Managed Apps filters vs. Managed Devices filters:** App Protection Policies only accept **Managed apps** filters using the `app.` prefix (`app.osVersion`), not `device.osVersion`. Using an **Include / Exclude** mirror on `FLT-iOS-MAM-OS26` prevents both duplicate-policy conflicts and coverage blind spots for unsupported legacy OS versions (`<26.0`) or future major launches (`iOS 28.0`).
- **Min OS version ladder order (`Warn` > `Block`):** Because Conditional Launch triggers whenever a device is *below* the entered value and applies the strictest matching action, **Warn** must always be set to a higher version than **Block access**—otherwise the hard block fires first and the warning never displays.
- **iOS MAM broker = Microsoft Authenticator:** Unenrolled BYOD iPhones require **Microsoft Authenticator** to register in Entra ID and satisfy `Require app protection policy`. Unlike Android, the native Company Portal app is not required on iOS.
- **`Report-only` false failures for MAM Conditional Access:** Entra Sign-in logs report `Report-only: Failure` for `Require app protection policy` even when configured properly, because the MAM compliance handshake only triggers once the policy is set to **On**. Always test with **On** scoped to a pilot group.
- **`Require approved client app` is deprecated:** Never build new Conditional Access policies using `Require approved client app`; use `Require app protection policy` exclusively.
- **Apple Intelligence controls on BYOD without MDM:** Setting **Send org data to other apps** to `Policy managed apps` automatically blocks **Apple Intelligence Writing Tools** and **Genmoji** inside Intune-SDK apps, and **Org data notifications = Block org data** blocks Apple Intelligence notification summaries.
- **Separate Managed vs. Unmanaged MAM policies:** If applying app-level DLP to Corporate Supervised ADE devices as well, create a dedicated `MAM-iOS-Corp-M365` policy targeting `Managed` devices with **PIN for access = Not required** to avoid redundant PIN prompts on top of `DDM-iOS-Corp-Passcode`.
- **Where to verify failures:** Check `Apps → Monitor → App protection status`, `Entra ID → Sign-in logs → Conditional Access tab`, and in-app diagnostics (`Help & Feedback → Intune Diagnostic Logs` in Outlook or `about:intunehelp` in Edge).

## Proof *(Optional)*
- *(Drop 1–2 tightly cropped, redacted screenshots: the Outlook-to-Notes copy/paste block dialog, `App protection status` showing `Checked in`, or `App selective wipe` showing `Completed`—blur UPNs, Tenant IDs, and Device IDs.)*
