# uem-engineering

Created by: Brent Cook

This is my personal repo for documenting my best practice approaches to unified endpoint management. Everything here was created in my own Intune and Entra ID lab tenant with physical test devices, and contains no sensitive data. The home servers for Windows and hybrid testing are the next part of the lab and haven't been built yet.

AI was used for initial layouts and templates, purely for the repo's structure.

Rather than step-by-step portal walkthroughs, the guides cover:
- **Architecture and design decisions:** why a pattern was chosen over the alternatives
- **Configuration:** the settings used and the reason for each one
- **Gotchas and troubleshooting:** failures, where to look and how to fix them, including examples I have seen in day-to-day work
- **Evidence:** redacted screenshots from the lab, being added guide by guide

---

## Completed guides

### Apple (iOS / iPadOS)
| Guide | Scope |
| --- | --- |
| [Apple Token setup & Configuration](docs/01-mobile-mdm/apple-token-setup.md) | Configuring the APNs, VPP and ADE tokens needed for supervised device management|
| [Modern Apple ADE Enrollment Policies](docs/01-mobile-mdm/Apple-ade-enrollment-policies.md) | Intune 2606+ Enrollment Policies, Enrollment Time Grouping (ETG), Platform Restrictions, default token policies, bulk Graph reassignment script ([`Migrate-AppleADEAssignments.ps1`](artifacts/powershell/Migrate-AppleADEAssignments.ps1)) |
| [iOS/iPadOS Configuration, DDM & JIT Registration (CFG)(DDM)](docs/01-mobile-mdm/ios-config-ddm-jit.md) | Declarative Device Management (DDM) software updates, Passcode & AI/Siri policies, OS-level DLP, Entra SSO app extension for Just-in-Time (JIT) registration |
| [iOS/iPadOS App Deployment & DDM VPP Migration](docs/01-mobile-mdm/ios-ddm-app-deployment.md) | Legacy MDM VPP vs. DDM VPP & LoB apps, Available intent in Company Portal, per-app DDM update/domain controls, unlimited VPP licenses, and safe side-by-side token migration |
| [iOS/iPadOS Device Compliance & Conditional Access (CA)](docs/01-mobile-mdm/ios-device-compliance.md) | Compliance policies, staged Actions for Noncompliance, Conditional Access (Compliant Device), and in-app JIT compliance |
| [iOS/iPadOS App Protection Policies (MAM)](docs/01-mobile-mdm/ios-app-protection-mam.md) | iOS Data Protection (DLP, Apple Intelligence SDK controls), Face ID/PIN, Conditional Launch (jailbreak/min iOS), Selective Wipe, and BYOD Conditional Access |
| [iOS/iPadOS App Configuration Policies (ACP)](docs/01-mobile-mdm/ios-app-configuration.md) | Managed Devices (MDM channel, `IntuneMAMUPN`) vs. Managed Apps (MAM channel) for Outlook, Teams, and Edge org-account lockdowns |

### Scripts
- [`Migrate-AppleADEAssignments.ps1`](artifacts/powershell/Migrate-AppleADEAssignments.ps1): moves Apple ADE devices from legacy enrollment profiles to the new enrollment policies in bulk through Microsoft Graph. It starts in dry-run mode, so you can preview the changes first.

---

## Lab

**In use now:** the Intune and Entra ID lab tenant, and the physical test devices.

**Planned:** two ThinkCentre servers for Windows and hybrid testing. The diagram shows the full intended design.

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
- **ThinkCentre 1 (7th-Gen i7 vPro, Proxmox VE 9.3):** Will host a Sysprepped Windows 11 Enterprise Evaluation template (q35, OVMF UEFI, Secure Boot, `swtpm` vTPM 2.0) for rapid Autopilot V1/V2 test clones, plus an optional Windows Server Domain Controller for Hybrid Entra Join and Cloud Kerberos Trust testing.
- **ThinkCentre 2 (7th-Gen i7 vPro, Proxmox VE 9.3):** Will host an Ubuntu Docker VM running local Gitea (work-in-progress staging), MkDocs Material (local portfolio preview), and PowerShell/Microsoft Graph automation scripts, alongside Proxmox Backup Server.
- **Physical Hardware:** Dedicated physical Apple and mobile test devices for hardware-bound features (Apple Business Manager ADE, Secure Enclave/Platform SSO, and BYOD MAM).

---

## Repository structure

```text
uem-engineering/
├── docs/
│   └── 01-mobile-mdm/    # Apple tokens, ADE, configuration, apps, compliance and MAM
└── artifacts/
    └── powershell/       # Microsoft Graph scripts
```

---

## Certification alignment

The finished and planned guides cover topics from:
- **Microsoft 365 Certified: Endpoint Administrator Associate (MD-102)** — Infrastructure prep, cross-platform enrollment, application lifecycle, endpoint security, and operations optimization.
- **Microsoft Certified: Identity and Access Administrator Associate (SC-300)** — Identity governance, Conditional Access, privileged access (PIM), and workload identities.
- **Google Cloud: Professional Google Workspace Administrator** — Identity & access, endpoint/Chrome management, mail security, Drive DLP/Vault governance, and operational automation.

---

## Security & Sanitization Notice

All scripts, JSON exports, logs, and screenshots in this repository are sanitized prior to publication. Tenant IDs, Subscription IDs, App Registration Client IDs, Group Object IDs, device serial numbers, hardware hashes, and corporate domains have been replaced with placeholder values (e.g., `00000000-0000-0000-0000-000000000000` and `contoso.com`). Everything is built in personal, non-proprietary environments.

---

## Roadmap

Planned next, starting with Android Enterprise:

- **Android Enterprise:** Android Enterprise Binding & Zero-Touch Setup; Android Enterprise Enrollment Policies & ETG; Android Configuration, Updates (CFG); Android Device Compliance & Conditional Access (CA); Android App Protection Policies (MAM); Android App Configuration Policies (ACP)
- **Mobile operations:** Mobile Incident Playbooks
- **Windows and hybrid endpoints:** Windows Autopilot: Classic (V1) vs. Device Preparation (V2); Win32 Packaging & Update Lifecycle; Windows Hardening, Self-Healing & Hybrid AD
- **macOS:** macOS Modern ADE & Platform SSO; DDM Updates, FileVault & Shell Automation
- **Entra ID and automation:** Zero Trust Conditional Access & Governance; Microsoft Graph SDK, DSC Backups & KQL
- **Google Workspace:** Google Workspace Foundation, Identity & Security; Google Endpoint Management & Chrome Enterprise; Gmail Security, Authentication & Routing; Google Drive Governance, DLP & Vault; Google Workspace Automation (GAM & Reporting); Google Workspace Incident Playbooks
