# uem-engineering

Created by: Brent Cook <br>
This Repo is primarily used as a personal repo to document my best practice approaches. Everything documented in this Github has been created in my own personal lab and does not have any sensitive data recorded. This repo will continue to expand as i build it, currently i have placeholders for planned projects to be completed in my UEM lab, but have full intention of creating them in my lab and documenting them here. There are elements of AI used within this project for initial layouts and templates however the use is purely for the repos structure.

Rather than step-by-step portal screenshots, every project in this repository documents:
- **Architecture & Design Decisions** (why a pattern was chosen over alternatives)
- **Exported Artifacts** (screenshots, sanitized JSON policies, PowerShell/shell scripts, and detection logic)
- **Validation Evidence** (observable sign-in logs, compliance flips, and endpoint outputs)
- **Troubleshooting Logs** (real and intentional failures, log paths, and root-cause fixes, examples i have seen in day to day work)

---

## Project Index

### Track 1: Mobile MDM & MAM Architecture

#### Apple (iOS / iPadOS)
| Project | Scope | Status |
| --- | --- | --- |
| [Apple Token setup & Configuration](docs/01-mobile-mdm/apple-token-setup.md) | Configuring apple tokens such as APNS, VPP & ADE, each token is necessary for Supervised device management.| Complete |
| [Modern Apple ADE Enrollment Policies](docs/01-mobile-mdm/apple-ade-enrollment-policies.md) | Intune 2606+ Enrollment Policies, Enrollment Time Grouping (ETG), Platform Restrictions, default token policies, bulk Graph reassignment script (`Migrate-AppleADEAssignments.ps1`) | Complete |
| [iOS/iPadOS Configuration, DDM & JIT Registration (CFG)(DDM)](docs/01-mobile-mdm/ios-config-ddm-jit.md) | Declarative Device Management (DDM) software updates, Passcode & AI/Siri policies, OS-level DLP, Entra SSO app extension for Just-in-Time (JIT) registration | Complete |
| [iOS/iPadOS App Deployment & DDM VPP Migration](docs/01-mobile-mdm/ios-ddm-app-deployment.md) | Legacy MDM VPP vs. DDM VPP & LoB apps, Available intent in Company Portal, per-app DDM update/domain controls, unlimited VPP licenses, and safe side-by-side token migration | Complete |
| [iOS/iPadOS Device Compliance & Conditional Access (CA)](docs/01-mobile-mdm/ios-device-compliance.md) | Compliance policies, staged Actions for Noncompliance, Conditional Access (Compliant Device), and in-app JIT compliance | Complete |
| [iOS/iPadOS App Protection Policies (MAM)](docs/01-mobile-mdm/ios-app-protection-mam.md) | iOS Data Protection (DLP, Apple Intelligence SDK controls), Face ID/PIN, Conditional Launch (jailbreak/min iOS), Selective Wipe, and BYOD Conditional Access | Complete |
| [iOS/iPadOS App Configuration Policies (ACP)](docs/01-mobile-mdm/ios-app-configuration.md) | Managed Devices (MDM channel, `IntuneMAMUPN`) vs. Managed Apps (MAM channel) for Outlook, Teams, and Edge org-account lockdowns | Complete |

#### Android Enterprise
| Project | Scope | Status |
| --- | --- | --- |
| [Android Enterprise Binding & Zero-Touch Setup](docs/01-mobile-mdm/android-mgp-and-zero-touch.md) | Managed Google Play (Entra-linked binding), Android Zero-Touch Enrollment (ZTE) & Samsung KME integration, Managed Google Play app publishing | Planned |
| [Android Enterprise Enrollment Policies & ETG](docs/01-mobile-mdm/android-enrollment-policies.md) | COBO, COPE, Dedicated, and BYOD Work Profile (AMAPI), Enrollment Time Grouping (ETG), Naming Templates, Platform Restrictions | Planned |
| [Android Configuration, Updates (CFG)](docs/01-mobile-mdm/android-config-updates-ai-dlp.md) | Android Settings Catalog & OEMConfig: Managed System Updates, Passcode, AI controls (Circle to Search, Gemini Nano/AICore, OEM AI), OS-level DLP, Authenticator SSO | Planned |
| [Android Device Compliance & Conditional Access (CA)](docs/01-mobile-mdm/android-device-compliance.md) | Play Integrity API (Basic/Device/Strong), Minimum Security Patch Level, staged Actions for Noncompliance, Entra Conditional Access (Compliant Device) | Planned |
| [Android App Protection Policies (MAM)](docs/01-mobile-mdm/android-app-protection-mam.md) | Android Data Protection (screen capture/Google Assistant blocks, DLP), Company Portal broker, Conditional Launch (root/Play Integrity/patch floor), Selective Wipe, BYOD CA | Planned |
| [Android App Configuration Policies (ACP)](docs/01-mobile-mdm/android-app-configuration.md) | Managed Devices (Managed Google Play Managed Configurations) vs. Managed Apps (MAM channel) for Outlook, Teams, and Edge org-account lockdowns | Planned |

#### Mobile Operations
| Project | Scope | Status |
| --- | --- | --- |
| [Mobile Incident Playbooks](docs/01-mobile-mdm/mobile-incident-playbooks.md) | APNS/ABM & Managed Google Play break-fix recovery, Selective Wipe vs. Retire behavior, Conditional Access sign-in log diagnosis | Planned |



### Track 2: Windows & Hybrid Endpoint Engineering
| Project | Scope | Status |
| --- | --- | --- |
| [Windows Autopilot: Classic (V1) vs. Device Preparation (V2)](docs/02-windows-endpoint/autopilot-v1-vs-v2.md) | Proxmox Windows 11 Eval golden image, hardware hash + ESP vs. ETG + Corporate Identifiers, OOBE diagnostics | Planned |
| [Win32 Packaging & Update Lifecycle](docs/02-windows-endpoint/win32-packaging-patching.md) | `.intunewin` packaging, PowerShell detection scripts, Supersedence, `IntuneManagementExtension.log` triage, Update Rings & Delivery Optimization | Planned |
| [Windows Hardening, Self-Healing & Hybrid AD](docs/02-windows-endpoint/hardening-and-remediations.md) | Silent BitLocker, Entra-backed Windows LAPS, ASR rules, Proactive Remediations, Custom Compliance, Hybrid Entra Join & Cloud Kerberos Trust | Planned |

### Track 3: macOS Enterprise Management
| Project | Scope | Status |
| --- | --- | --- |
| [macOS Modern ADE & Platform SSO](docs/03-macos-enterprise/macos-ade-platform-sso.md) | Modern macOS Enrollment Policies + ETG, Platform SSO (PSSO) user-group targeting, Entra PRT validation across Safari, Edge, and M365 apps | Planned |
| [DDM Updates, FileVault & Shell Automation](docs/03-macos-enterprise/ddm-filevault-scripting.md) | Declarative Device Management (DDM) updates, FileVault escrow/rotation, PKG/DMG deployment, PPPC profiles, Shell & Custom Attribute scripts | Planned |

### Track 4: Entra ID, Zero Trust & Automation
| Project | Scope | Status |
| --- | --- | --- |
| [Zero Trust Conditional Access & Governance](docs/04-entra-automation/zero-trust-conditional-access.md) | Cross-platform Conditional Access with device filters, cloud-only Emergency Access accounts, Entra PIM, Scoped Intune RBAC | Planned |
| [Microsoft Graph SDK, DSC Backups & KQL](docs/04-entra-automation/graph-sdk-and-dsc-backups.md) | Least-privilege App Registrations, Graph PowerShell reporting, JSON config backups (`IntuneManagement` / `Microsoft365DSC`), KQL Device Query | Planned |

### Track 5: Google Workspace Administration & Endpoint Management
| Project | Scope | Status |
| --- | --- | --- |
| [Google Workspace Foundation, Identity & Security](docs/05-google-workspace/gws-identity-and-security.md) | Organizational Units (OUs), Admin RBAC, 2-Step Verification (2SV) enforcement, Groups governance, and Entra ID ↔ Google Workspace SSO/SCIM federation | Planned |
| [Google Endpoint Management & Chrome Enterprise](docs/05-google-workspace/gws-endpoint-and-chrome.md) | Fundamental vs. Advanced Endpoint Management (iOS/Android/Windows), Chrome Enterprise Core / ChromeOS policies, and Context-Aware Access (Zero Trust) | Planned |
| [Gmail Security, Authentication & Routing](docs/05-google-workspace/gws-gmail-security-routing.md) | SPF, DKIM, DMARC, MTA-STS, inbound/outbound routing rules, spam/phishing baselines, and email compliance rules | Planned |
| [Google Drive Governance, DLP & Vault](docs/05-google-workspace/gws-drive-dlp-vault.md) | Shared Drives architecture, external sharing controls, Drive Data Loss Prevention (DLP) rules, and Google Vault retention, holds & eDiscovery | Planned |
| [Google Workspace Automation (GAM & Reporting)](docs/05-google-workspace/gws-gam-automation.md) | Bulk user/group/device administration, license & stale-account auditing, and automated offboarding scripts using GAM | Planned |
| [Google Workspace Incident Playbooks](docs/05-google-workspace/gws-incident-playbooks.md) | Compromised account containment, leaver/offboarding data transfer & Vault hold workflow, and Audit Log investigation | Planned |

---

## Personal Home Lab Architecture

The lab has not been built yet but the intended structure is documented below. This Lab structure will be beneficial for testing Windows and linux devices within this project:

```mermaid
flowchart TB
    subgraph Cloud["Microsoft Cloud Lab"]
        Entra["Microsoft Entra ID<br/>CA, PIM, Dynamic Groups, App Regs"]
        Intune["Microsoft Intune<br/>Policies, Compliance, Apps, Remediations"]
        Entra <--> Intune
    end

    subgraph Node1["ThinkCentre 1 — Proxmox VE 9.3 (Endpoint & Hybrid Lab)"]
        Win11["Windows 11 Eval Clones<br/>OVMF UEFI, Secure Boot, vTPM 2.0"]
        AD["Windows Server DC + Entra Connect<br/>(Optional Hybrid & Cloud Kerberos Lab)"]
    end

    subgraph Node2["ThinkCentre 2 — Proxmox VE 9.3 (Ops, Docs & Backup)"]
        Docker["Ubuntu Docker VM<br/>MkDocs Material, Local Gitea, Graph Runner"]
        PBS["Proxmox Backup Server (PBS)"]
    end

    subgraph Physical["Physical Test Devices"]
        Mac["Physical Mac<br/>ABM ADE, Platform SSO, FileVault"]
        Mobile["iOS / Android Devices<br/>ADE, Work Profile, BYOD MAM"]
    end

    Win11 <--> Intune
    AD <--> Entra
    Mac <--> Intune
    Mobile <--> Intune
    Docker --> Intune
    Docker -. "Sanitized Docs & Scripts" .-> GitHub["Public GitHub Portfolio"]
```

- **Cloud Control Plane:** Dedicated Microsoft Intune and Entra ID lab tenant.
- **ThinkCentre 1 (7th-Gen i7 vPro, Proxmox VE 9.3):** Hosts a Sysprepped Windows 11 Enterprise Evaluation template (q35, OVMF UEFI, Secure Boot, `swtpm` vTPM 2.0) for rapid Autopilot V1/V2 test clones, plus an optional Windows Server Domain Controller for Hybrid Entra Join and Cloud Kerberos Trust testing.
- **ThinkCentre 2 (7th-Gen i7 vPro, Proxmox VE 9.3):** Hosts an Ubuntu Docker VM running local Gitea (work-in-progress staging), MkDocs Material (local portfolio preview), and PowerShell/Microsoft Graph automation scripts, alongside Proxmox Backup Server.
- **Physical Hardware:** Dedicated physical Apple and mobile test devices for hardware-bound features (Apple Business Manager ADE, Secure Enclave/Platform SSO, and BYOD MAM).

---

## Repository Structure

```text
uem-engineering/
├── docs/
│   ├── 01-mobile-mdm/        # Apple ADE, Android Enterprise, MAM & incident playbooks
│   ├── 02-windows-endpoint/  # Autopilot V1/V2, Win32 apps, patching & hardening
│   ├── 03-macos-enterprise/  # macOS ADE, Platform SSO, DDM & shell automation
│   ├── 04-entra-automation/  # Conditional Access, PIM, Graph SDK & KQL
│   └── 05-google-workspace/  # Workspace Identity, Chrome/UEM, Gmail, Drive DLP, Vault & GAM
├── artifacts/
│   ├── json-policies/        # Sanitized Intune JSON policy exports
│   ├── powershell/           # Detection, remediation, compliance & Graph scripts
│   ├── macos-shell/          # macOS shell & Custom Attribute scripts
│   └── gam/                  # Sanitized Google Workspace GAM automation scripts
└── assets/
    ├── diagrams/             # Architecture diagrams
    └── screenshots/          # Redacted verification evidence
```

---

## Industry Standards & Certification Alignment

The builds in this repository map directly to enterprise endpoint and identity engineering domains covered by:
- **Microsoft 365 Certified: Endpoint Administrator Associate (MD-102)** — Infrastructure prep, cross-platform enrollment, application lifecycle, endpoint security, and operations optimization.
- **Microsoft Certified: Identity and Access Administrator Associate (SC-300)** — Identity governance, Conditional Access, privileged access (PIM), and workload identities.
- **Google Cloud: Professional Google Workspace Administrator** — Identity & access, endpoint/Chrome management, mail security, Drive DLP/Vault governance, and operational automation.


---

## Security & Sanitization Notice

All scripts, JSON exports, logs, and screenshots in this repository are sanitized prior to publication. Tenant IDs, Subscription IDs, App Registration Client IDs, Group Object IDs, device serial numbers, hardware hashes, and corporate domains have been replaced with placeholder values (e.g., `00000000-0000-0000-0000-000000000000` and `contoso.com`). Everything is built in personal non-proprietary environments. 
