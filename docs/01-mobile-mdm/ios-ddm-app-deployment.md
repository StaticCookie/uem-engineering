# iOS/iPadOS App Deployment & DDM VPP Migration

## What & Why
Modernizes iOS/iPadOS app delivery by introducing **Declarative Device Management (DDM)** for Apple VPP apps—enabling autonomous on-device app updates, per-app DDM controls, **unlimited VPP licensing** for free apps, and the real-time **Available** self-service catalog inside Company Portal.

Because DDM-managed apps do not currently support Intune MDM App Configuration Policies (`ACP-iOS-MDM-*`), this architecture runs **two ABM Locations side by side**: non-M365 apps migrate to DDM VPP, while Microsoft 365 apps remain on legacy MDM VPP until DDM app configuration reaches parity.

I am specifically leaving out any lab credentials from this document, i will leave placeholders instead `(e.g. <Original ABM Location>)`

---

## Configuration

### 1. Parallel VPP Token & App Classification Split
**Path:** `Tenant administration → Connectors and tokens → Apple VPP tokens`

| Token | ABM Location | Management Type | Assigned App Scope | Why |
| --- | --- | --- | --- | --- |
| `VPP-ABM-Lab-Legacy` | `<Original ABM Location>` | `Mobile device management (MDM)` | **Microsoft 365 apps** (`Outlook`, `Teams`, `Edge`) & Intune App SDK LoB apps | Retains MDM App Configuration Policy (`IntuneMAMUPN` / email profile) support |
| `VPP-ABM-Lab-DDM` | `<Dedicated DDM ABM Location>` | `Declarative device management (DDM)` | **Company Portal** + **non-M365 VPP apps** *(iOS/iPadOS 18+)* | Enables DDM Available catalog, per-app DDM controls, and unlimited free VPP licenses |

### 2. DDM Per-App Assignment Settings
**Path:** `Apps → All apps → [DDM App] → Properties → Assignments → [Group Settings]`

| Per-App DDM Setting | Configured Value | OS Requirement | Why |
| --- | --- | --- | --- |
| **Assignment Intent** | `Required` *(Device/User group)* or `Available` *(User group only)* | iOS/iPadOS 18+ | Surfaces self-service apps with real-time progress in Company Portal |
| **License Type** | `Device licensing` | iOS/iPadOS 18+ | Silent deployment without Apple Account prompts; supports **Unlimited** free licenses |
| **Automatic app updates** | `<Always on / App Store settings>` | iOS/iPadOS 26+ | Updates managed apps autonomously on-device without waiting for MDM check-ins |
| **Allow downloads over cellular** | `<Yes / No>` | iOS/iPadOS 26+ *(Supervised)* | Controls cellular data usage for background updates |
| **Associated Domains** | `<Optional / Not configured>` | iOS/iPadOS 18+ | Configures Universal Links / Shared Web Credentials per app |
| **Tap to pay screen lock enabled** | `<Optional / Not configured>` | iOS/iPadOS 18+ | Enforces screen lock after supported Tap to Pay transactions |

---

## Legacy MDM VPP → DDM VPP Migration Plan

1. **Audit & Classify App Inventory:**
   - **Migrate to DDM:** Non-M365 VPP apps and standard LoB apps targeting `iOS/iPadOS 18+` with no MDM App Configuration dependency.
   - **Retain on Legacy MDM:** Microsoft 365 apps relying on `ACP-iOS-MDM-*` payloads, Intune App SDK-wrapped `.ipa` apps, and any devices below `iOS 18`.
2. **Provision Parallel ABM Location & Token:** Create a dedicated Location in Apple Business Manager (never reuse or convert the production MDM token in place), acquire licenses (using **Unlimited** where available), and upload the `.vpptoken` into Intune with Management Type set to **DDM**.
3. **Cut Over Company Portal First:** Deploy DDM-managed **Company Portal** to the pilot group and simultaneously exclude that group from the legacy MDM Company Portal assignment so the DDM Available catalog activates.
4. **Wave-Based Non-M365 App Cutover:** Assign migrated DDM apps to pilot, then broad waves while excluding each wave from the corresponding legacy MDM app assignment to prevent DDM vs. `InstallApplication` collisions.
5. **Reclaim Licenses & Track Parity:** Transfer unused licenses in ABM from the legacy Location to the DDM Location. Hold the legacy VPP token solely for M365/ACP-dependent apps until Microsoft adds DDM App Configuration support.

---

## Gotchas & Troubleshooting
- **No MDM App Configuration on DDM apps:** Deploying Outlook, Teams, or Edge via DDM prevents `ACP-iOS-MDM-*` policies from applying. Keep all ACP-dependent apps on the legacy MDM VPP token.
- **Never convert a VPP token in place:** Re-uploading or changing management type on an existing ABM Location token risks wiping existing **Available** app assignments—always stand up a new ABM Location.
- **Empty Available Apps tab in Company Portal:** If Company Portal remains deployed via legacy MDM instead of DDM, DDM Available apps will not appear to users.
- **DDM vs. Legacy MDM collision:** If both tokens target the same app on a device, Apple's DDM framework takes precedence and causes the legacy MDM `InstallApplication` command to fail.
- **Single-MDM token rule still applies:** Each ABM Location `.vpptoken` must remain bound to a single Intune tenant to avoid license hijacking between Lab and Prod.
- **Where to verify:** Check `Tenant administration → Connectors and tokens → Apple VPP tokens` (token status and Unlimited license counts) and `Devices → All devices → [Device] → Managed apps` (live install state).
