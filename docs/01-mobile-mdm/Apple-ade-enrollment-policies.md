# Modern Apple ADE **Enrollment Policies** (Intune 2606+)

## What & Why
Intune has replaced legacy Apple ADE Enrollment **profiles** (now frozen) with Intune's modern Enrollment **policies** framework to support newer Setup Assistant screens, instant Day-0 group targeting via **Enrollment Time Grouping (ETG)**, and **Just-in-Time (JIT) registration** without relying on automatic Company Portal delivery.

Frustratingly, in order to set them up in an existing tenant you require to manually assign devices to the new policies as existing devices will continue being directed to the deprecated enrollment profiles. Within this repo i have included a script that requires very little input and can the devices between the profiles/policies see: artifacts/powershell/Migrate-AppleADEAssignments.ps1
## Configuration

### 1. Prerequisites & Supporting Config
| Component | Portal Path | Configured Value | Why |
| --- | --- | --- | --- |
| **Apple Integration** | `Tenant administration` / `Enrollment program tokens` | Active APNs Push Cert + synced ABM/ASM `.p7m` token | Required for Apple ADE sync |
| **Platform Restrictions** | `Devices → Device onboarding → Enrollment → Device platform restriction` | Target Apple platform: **Allow**<br>Personally owned: **Block** | Blocking the whole platform breaks corporate ADE with `Invalid Profile` |
| **ETG Security Group** | `Entra ID → Groups` | Name: `<e.g., SG-Devices-iOS-ADE-Corp>`<br>Type: **Security (Assigned)**<br>Owner: **`Intune Provisioning Client`** | Static group required for instant Day-0 ETG assignment |
| **Token Scope Tags** *(tvOS / visionOS only)* | `Enrollment program tokens → [Token]` | Apply required Scope Tags *before* creating policy | Later token Scope Tag edits do not retroactively update existing policies |

### 2. Enrollment Policy Settings
**Path:** `Enrollment program tokens → [Token] → Enrollment policies`

#### Default Enrollment Policy
| Setting | Configured Value | Why |
| --- | --- | --- |
| **Platform** | `iOS/iPadOS` | Target ADE fleet |
| **Policy Name** | `ADE-iOS-Corp-Standard` | Standard naming convention |
| **Description** | `iOS ADE Enrollment Policy for Standard Corporate Devices.`<br>`Automatic assignment group: Devices-iOS-ADE-Corp`<br>`Device name template: CORP-IOS-{{SERIAL}}` | N/A |
| **Enrollment Time Grouping** | `Devices-iOS-ADE-Corp` | Adds device automatically to a static group during enrollment to avoid dynamic group lag |
| **User Affinity** | Enroll with User Affinity | Links corporate device to Entra user identity |
| **Authentication Method** | Setup Assistant with modern authentication | Company Portal is no longer auto-delivered; removes legacy auth dependency |
| **Default Token Policy** | **Enabled** (set as default on token) | Prevents immediate Setup Assistant failure on newly synced, unassigned devices, Needs to be completed outside the setup |
| **Device Naming Template** | `CORP-IOS-{{SERIAL}}` | Standard device inventory naming |
| **Department** | `Brentco` | Adds a Department for device enrollment (field is required)|
| **Department Phone** | `+61 1234 5678` | Adds a support number for the department (field is required)|
| **Setup Assistant Screens** | Hide non-corporate consumer panes *(incl. Apple Intelligence / Action Button as needed)* | Streamlines zero-touch onboarding |

#### Kiosk Enrollment Policy
| Setting | Configured Value | Why |
| --- | --- | --- |
| **Platform** | `iOS/iPadOS` | Target ADE fleet |
| **Policy Name** | `ADE-iOS-Kiosk-Standard` | Standard naming convention |
| **Description** | `iOS ADE Enrollment Policy for Kiosk Devices.`<br>`Automatic assignment group: Devices-iOS-ADE-Kiosk`<br>`Device name template: <KIOSK-IOS-{{SERIAL}}>` | N/A |
| **User Affinity** | Enroll without User Affinity |Sets up Device without need for a licensed user account, perfect for shared devices. |
| **Enrollment Time Grouping** | `Devices-iOS-ADE-Kiosk` | Adds device automatically to a static group during enrollment to avoid dynamic group lag |
| **Device Naming Template** | `KIOSK-IOS-{{SERIAL}}` | Standard device inventory naming |
| **Department** | `Brentco` | Adds a Department for device enrollment (field is required)|
| **Department Phone** | `+61 1234 5678` | Adds a support number for the department (field is required)|
| **Setup Assistant Screens** | Hide non-corporate consumer panes *(incl. Apple Intelligence / Action Button as needed)* | Streamlines zero-touch onboarding |


## Gotchas & Operational Notes
- **Invalid Profile error:** Never block the entire Apple platform in Device Platform Restrictions—only block *personally owned* enrollments.
- **No retroactive changes:** Enrollment policies only evaluate during Setup Assistant. Roll them out to unactivated stock, spares, and wiped/reprovisioned devices.
- **Keep legacy profiles for active stock:** Do not delete legacy Enrollment Profiles still tied to active devices, or device-name enforcement stops for those devices until they are wiped or retired.
- **Monitor ETG drift:** Periodically check `Devices → Monitor → Enrollment time grouping failures` to catch silent group-assignment failures.

Process for devices assigned legacy profiles: [Link](https://github.com/StaticCookie/uem-engineering/blob/051f8690e45f1a48120c480afbb83b81a2a74f4c/Track%201%3A%20Mobile%20MDM%20%26%20MAM%20Architecture/artifacts/powershell/Migrate-AppleADEAssignments.ps1)<br>
Microsoft documentation [Link](https://learn.microsoft.com/en-us/intune/device-enrollment/apple/setup-automated-ios)


## Evidence
- <img width="589" height="242" alt="Screenshot 2026-12-07 at 1 35 56 pm" src="https://github.com/user-attachments/assets/d97afa56-b335-48b3-aa91-80c25b076c66" />
- <img width="589" height="242" alt="image" src="https://github.com/user-attachments/assets/57b2092c-8226-493a-8ada-c4474789c5b5" />

