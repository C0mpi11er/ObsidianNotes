# 🛡️ WINDOWS HARDENING & DEFENSE CHECKLIST
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR]
> **Mission:** Eliminate local privilege escalation vectors, reduce the attack surface, and establish a resilient, auditable Windows environment.
> 
> **Rule:** Never blindly implement widespread hardening measures. Tailor controls to the organization's specific mission, operating environment, and data sensitivity.
> 
> **HUD:** 🟢 Baseline → 🟡 Configuration → 🟠 Auditing → 🔴 Threat Hunting

---

## 🧭 00 — MISSION CONTROL

> [!CHECK] **Pre-Hardening Assessment**
> - [ ] Identify data sensitivity (PHI, financial, trade secrets, public).
> - [ ] Select compliance frameworks (DISA STIGs, ISO27001, PCI-DSS, HIPAA).
> - [ ] Establish a development/testing environment for update/policy rollouts.
> - [ ] Document current baseline configuration before applying changes.

> [!ATTENTION] **Core Philosophy**
> Audits and configuration reviews are *not* a replacement for penetration testing. They are "box-checking" exercises that must supplement regular vulnerability scans, hands-on assessments, and strong patch management programs.

---

## 🏗️ 01 — SECURE OS INSTALLATION

> [!TLDR]
> A clean, standardized OS image prevents bloatware, unpatched vulnerabilities, and configuration drift from day one.

- [ ] Utilize a clean, official Windows OS ISO (via Microsoft Media Creation Tool).
- [ ] Deploy via Windows Deployment Services (WDS) or System Center Configuration Manager (SCCM).
- [ ] Pre-install only applications required for daily employee duties.
- [ ] Pre-apply and test all major/minor security updates in a development environment.
- [ ] Remove all manufacturer bloatware and unwanted preinstalled software.

> [!EXAMPLE] **Standardized Image Checklist**
> - Base OS installed and fully patched.
> - Unnecessary services disabled (e.g., Print Spooler on non-print servers).
> - Default local administrator account disabled or renamed.
> - Custom security baseline applied prior to domain join.

---

## 🔄 02 — UPDATES AND PATCHING

> [!TLDR]
> Consistent, tested patching is the most effective defense against known public exploits and vulnerability chains.

- [ ] Configure Windows Server Update Services (WSUS) for centralized update management.
- [ ] Prevent hosts from flooding Microsoft servers by routing through WSUS.
- [ ] Enforce regular host reboots to finalize update installations.
- [ ] **CRITICAL:** Test all update rollouts in a development setting before enterprise-wide deployment.

> [!EXAMPLE] **Windows Update Orchestrator Cycle**
> 1. **Scan:** Orchestrator checks WSUS/Microsoft servers at randomized intervals.
> 2. **Evaluate:** Compares available updates against host configuration.
> 3. **Download:** Pulls only necessary files (verified via manifests) to temp folder.
> 4. **Install:** Installer agent applies the updates (not yet finalized).
> 5. **Finalize:** Orchestrator reboots host to commit service/setting modifications.

---

## ⚙️ 03 — CONFIGURATION MANAGEMENT

> [!TLDR]
> Centralized, granular control over user and computer settings prevents configuration drift and enforces security baselines.

- [ ] Utilize Group Policy Management Console (GPMC) or PowerShell for centralized management.
- [ ] Apply Local Group Policy for standalone hosts (Computer Configuration → Windows Settings → Security Settings).
- [ ] Manage browser settings, background tasks, and Windows Defender scan schedules via GPO.
- [ ] Document and plan the implementation of every new or modified Group Policy.

> [!WARNING] **GPO Implementation Risk**
> Group Policy is highly granular. A misconfigured GPO can break critical business applications or lock out administrators. Always test in a controlled OU first.

---

## 👥 04 — USER MANAGEMENT & ACCESS CONTROL

> [!TLDR]
> Enforce least privilege, strong authentication, and strict account lifecycle management to prevent credential abuse.

- [ ] Limit the total number of user and local admin accounts per system.
- [ ] Enforce strong password policies via GPO: `Computer Configuration\Windows Settings\Security Settings\Account Policies\Password Policy`.
- [ ] Configure "Enforce password history" (e.g., remember last 6 passwords) to prevent reuse.
- [ ] Mandate Two-Factor Authentication (2FA) requiring something you *know* (password) + something you *have* (token/app).
- [ ] Audit and remove users from groups granting excessive rights (e.g., regular users in Domain Admins).
- [ ] Enforce strict login restrictions (e.g., Logon Hours, Logon To) for all administrator accounts.
- [ ] Ensure valid and invalid login attempts are logged and actively monitored.

---

## 🔍 05 — AUDITING & COMPLIANCE

> [!TLDR]
> Periodic, structured reviews ensure that hardening measures remain intact and compliant with industry standards.

- [ ] Import and utilize **DISA Security Technical Implementation Guides (STIGs)** via STIG Viewer.
- [ ] Leverage **Microsoft's Security Compliance Toolkit** for baseline comparisons.
- [ ] Align controls with relevant frameworks (ISO27001, PCI-DSS, HIPAA) based on data types stored.
- [ ] Treat compliance checklists as reference guides, not the sole basis of the security program.
- [ ] Supplement audits with regular vulnerability scans (e.g., Nessus) and penetration tests.

> [!EXAMPLE] **STIG Audit Workflow**
> 1. Download the latest Windows STIG Checklist (`.ckl` file).
> 2. Import into DISA STIG Viewer.
> 3. Step through each Rule ID (e.g., V-220716 for password expiration).
> 4. Review the right-pane details for required actions and compliance checks.
> 5. Mark status (Open, Not Reviewed, Not Applicable, CAT I/II/III finding).

---

## 📝 06 — ADVANCED LOGGING & MONITORING

> [!TLDR]
> Proper log correlation is the difference between missing a breach and hunting down a threat actor in real-time.

- [ ] Deploy **Sysmon** (Sysinternals Suite) for enhanced, persistent host logging.
- [ ] Forward Sysmon logs to a centralized SIEM for correlation and analysis.
- [ ] Monitor the specific Event Viewer hive: `Applications and Service Logs\Microsoft\Windows\Sysmon\Operational`.
- [ ] Implement network monitoring solutions (PacketBeat, Security Onion, IDS/IPS sensors).
- [ ] Correlate host-level process execution with network-level traffic logs.

> [!CHECK] **Sysmon Key Telemetry**
> - [ ] Process creation and termination (with command-line arguments).
> - [ ] Network connections (source/destination IP and port).
> - [ ] File creation time changes and registry modifications.
> - [ ] Driver loads and raw disk access attempts.

---

## 🛡️ 07 — KEY HARDENING MEASURES CHECKLIST

> [!DANGER] **Critical Execution Vectors**
> Attackers frequently abuse misconfigured scheduled tasks, writable directories, and cleartext credentials to escalate privileges.

- [ ] **Disk Security:** Enable Secure Boot and BitLocker disk encryption on all endpoints.
- [ ] **Path Auditing:** Audit all writable files, directories, and binaries capable of launching other apps.
- [ ] **Scheduled Tasks:** Ensure tasks/scripts running with elevated privileges use **absolute paths** for all binaries/executables.
- [ ] **Credential Hygiene:** NEVER store credentials in cleartext in world-readable files or shared drives.
- [ ] **Housekeeping:** Regularly clean up user home directories and PowerShell history (`ConsoleHost_history.txt`).
- [ ] **Library Protection:** Ensure low-privileged users cannot modify custom DLLs/libraries called by high-privilege programs.
- [ ] **Attack Surface Reduction:** Remove unnecessary packages, roles, and services.
- [ ] **Advanced Protections:** Enable Windows Device Guard and Credential Guard (Windows 10 / Server 2016+).
- [ ] **Policy Enforcement:** Use GPO to strictly enforce all the above configuration changes.

---

## 🧠 08 — EXAM & OPERATIONAL MENTAL MODEL

```text
WINDOWS HARDENING LIFECYCLE
│
├── 1. BUILD: Clean ISO → WDS/SCCM → Remove Bloat → Pre-patch
├── 2. CONFIGURE: GPO Enforcement → Least Privilege → 2FA → Absolute Paths
├── 3. PROTECT: BitLocker → Credential Guard → Sysmon Deployment
├── 4. MAINTAIN: WSUS Patching (Test → Deploy → Reboot)
├── 5. AUDIT: DISA STIGs → MS Compliance Toolkit → Nessus Scans
└── 6. HUNT: SIEM Log Correlation (Sysmon + Network Traffic)
```

> [!SUCCESS] **The Defender's Mindset**
> System hardening is equally critical for small companies and large enterprises. Attackers do not care who the victim is; they care about the path of least resistance. By eliminating "low-hanging fruit" (cleartext passwords, writable system paths, unpatched services), you force attackers into complex, noisy exploit development that is easily detected by proper logging.

---

## 📚 09 — KEY TAKEAWAYS & NEXT STEPS

> [!ABSTRACT] Must Remember
> 1. **Test Before Deployment:** Never push updates or GPOs enterprise-wide without dev testing.
> 2. **Logs are Useless Without Correlation:** Sysmon is powerful, but only if shipped to a SIEM and actively monitored.
> 3. **Compliance ≠ Security:** Passing a STIG audit does not mean you are immune to a skilled penetration tester.
> 4. **Context Matters:** Tailor hardening to the business mission. Over-hardening can break critical workflows.

> [!QUESTION] Practice & Validation
> - [ ] Can you locate and modify the Password Policy in GPMC?
> - [ ] Have you deployed and configured a custom Sysmon XML configuration file?
> - [ ] Can you identify a scheduled task vulnerable to path hijacking and remediate it?
> - [ ] Have you run a STIG Viewer checklist against a baseline Windows 10/11 VM?

---

*This module concludes the Windows Hardening defensive posture. A strong defense directly informs offensive methodology: by understanding how systems are hardened, penetration testers can better identify the rare misconfigurations that slip through the cracks.*

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

