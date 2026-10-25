---
title: "NetExec (NXC) — Active Directory & Lateral Movement Field Manual"
aliases:
  - NXC Field Manual
  - NetExec Cheat Sheet
tags:
  - cybersecurity
  - pentesting
  - netexec
  - nxc
  - active-directory
  - oscp
  - cpts
---

# NetExec (NXC) — Active Directory & Network Field Manual

> [!TLDR] Mission
> **NetExec (`nxc`)** automates network-service enumeration and credential validation across protocols such as SMB, LDAP, WinRM, MSSQL, SSH, RDP, FTP, WMI, VNC, and NFS.
>
> **FLOW:** `Discover → Identify protocol → Test access → Enumerate → Assess privileges → Validate impact → Record evidence → Clean up`
>
> **Rule:** Use `nxc <protocol> --help` and `nxc <protocol> -L` before assuming a flag or module exists. NetExec changes over time; local help is the final syntax check.

> [!WARNING] Scope
> Use only on systems covered by your authorization and rules of engagement. Password testing, remote command execution, file transfer, and privileged enumeration can cause account lockouts, service disruption, or expose sensitive data. Avoid secret dumping, persistence, evasion, and destructive actions unless separately and explicitly authorized.

---

## 0. NXC Mental Model

```bash
nxc <protocol> <target(s)> [authentication] [options]
```

| Part | Meaning | Examples |
|---|---|---|
| Protocol | Service adapter | `smb`, `ldap`, `winrm`, `mssql`, `ssh` |
| Target | IP, hostname, range, or target file as supported | `10.10.10.5`, `10.10.10.0/24` |
| Authentication | User/password/hash/Kerberos options vary by protocol | `-u user -p 'password'` |
| Enumeration | Protocol-specific switches | `--shares`, `--users`, `--groups` |
| Module | Add-on functionality | `-M <module>` |
| Module options | Key/value options for that module | `-o KEY=value` |

> [!EXAMPLE] Discover supported syntax first
> ```bash
> nxc --help
> nxc smb --help
> nxc ldap --help
> nxc winrm --help
> nxc smb -L
> nxc smb -M <module> --options
> ```
> `-L` lists modules for the selected protocol. `--options` displays options for a chosen module. Confirm exact names and flags locally before running a command.

---

## 1. Initial Enumeration — No Credentials

> [!CHECK] Goal
> Identify exposed services, host/domain information, SMB signing, and whether anonymous or guest access is permitted.

> [!EXAMPLE] SMB discovery
> ```bash
> # One host
> nxc smb <TARGET>
>
> # Authorized subnet sweep
> nxc smb <CIDR>
>
> # Test a null/empty credential pair
> nxc smb <TARGET> -u '' -p ''
>
> # Test guest-style access (behavior varies by target)
> nxc smb <TARGET> -u 'guest' -p ''
>
> # Save hosts where SMB signing is not required
> nxc smb <CIDR> --gen-relay-list smb-signing-not-required.txt
> ```
> **Look for:** hostname, OS/build clues, domain/workgroup, SMB dialect, signing requirement, anonymous/guest behavior, and which hosts respond.

> [!WARNING] SMB signing
> A host not requiring SMB signing is a **relay-relevant condition**, not proof that a relay attack is possible. Confirm the authentication path, target services, protections, and engagement scope before drawing conclusions.

> [!CHECK] Decision
> - **Anonymous/guest access works?** Record exactly which operations are allowed, then enumerate only those.
> - **Signing not required?** Record the host for exposure assessment; do not treat this alone as compromise.
> - **Access denied or no output?** Verify routing, port reachability, DNS, protocol, and local NXC syntax before concluding the service is secure.

---

## 2. Domain & Host Discovery

> [!EXAMPLE] SMB and LDAP domain context
> ```bash
> # Host / domain details over SMB
> nxc smb <DC_OR_HOST>
>
> # Domain computers (requires supported permissions)
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --computers
>
> # Domain SID
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --get-sid
>
> # Domain users / groups
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --users
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --groups
> ```
> **Look for:** domain/FQDN, DC hostnames, user and group names, machine accounts, trust/domain clues, naming conventions, and mismatches between IPs and DNS names.

> [!CHECK] DNS and domain resolution
> - [ ] Add relevant DC and host mappings to `/etc/hosts` when lab DNS is unavailable.
> - [ ] Prefer the correct FQDN when Kerberos is involved.
> - [ ] Confirm the domain name rather than guessing from a hostname.
> - [ ] If LDAP fails during domain discovery, verify name resolution and connectivity to the DC.

---

## 3. Credential Validation — Controlled and In-Scope

> [!EXAMPLE] Validate a known credential
> ```bash
> # Password authentication
> nxc smb <TARGET_OR_CIDR> -u '<USER>' -p '<PASSWORD>'
>
> # NTLM hash authentication where supported
> nxc smb <TARGET_OR_CIDR> -u '<USER>' -H '<NTLM_HASH>'
>
> # Explicit domain (useful when automatic discovery fails)
> nxc winrm <TARGET_OR_CIDR> -d '<DOMAIN>' -u '<USER>' -p '<PASSWORD>'
> ```
> **Look for:** successful authentication (`[+]`), account/domain context, host reachability, and privilege indicators such as `(Pwn3d!)` where that protocol reports them. A valid login does not mean the account is an administrator.

> [!WARNING] Password spraying
> Only perform credential testing when explicitly permitted. Confirm the lockout policy and test window first; use the least aggressive method, limit attempts, and monitor failures. NXC supports file-based credential testing and `--no-bruteforce` for paired lists, but the exact combination behavior should be checked in `nxc <protocol> --help`.
>
> ```bash
> # One approved password against a prepared user list
> nxc smb <DC_OR_CIDR> -u users.txt -p '<APPROVED_TEST_PASSWORD>' --continue-on-success
> ```
> Do not use this example unless password spraying is within the rules of engagement. `--continue-on-success` continues after a successful match; it is not a safety control.

### Authentication formats to remember

| Situation | Pattern |
|---|---|
| Username + password | `-u '<USER>' -p '<PASSWORD>'` |
| Username list + one password | `-u users.txt -p '<PASSWORD>'` |
| Username + NTLM hash | `-u '<USER>' -H '<NTLM_HASH>'` |
| Domain context | `-d '<DOMAIN>'` |
| Kerberos | `-k` / protocol-specific Kerberos options; check local help |
| Credential already stored in NXC DB | `-id <CREDENTIAL_ID>` where supported |

> [!ABSTRACT] Shell quoting
> Quote passwords containing `!`, spaces, `$`, or other shell metacharacters. Avoid putting real credentials in shared notes, screenshots, shell history, or command logs.

---

## 4. Authenticated SMB Enumeration

> [!EXAMPLE] Core enumeration
> ```bash
> # Shares and access
> nxc smb <TARGET> -u '<USER>' -p '<PASSWORD>' --shares
>
> # Domain users / groups / computers
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --users
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --groups
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --computers
>
> # Domain password policy
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --pass-pol
>
> # RID-based user/group enumeration (where supported)
> nxc smb <DC> -u '<USER>' -p '<PASSWORD>' --rid-brute <MAX_RID>
>
> # Local groups (permissions required)
> nxc smb <TARGET> -u '<USER>' -p '<PASSWORD>' --local-group
> ```
> **Look for:** readable shares, write permissions, backup/config files, scripts, deployment artifacts, usernames, privileged groups, password policy, and reused credentials disclosed in files.

> [!CHECK] Share workflow
> - [ ] Enumerate shares.
> - [ ] Note share permissions and access denied results.
> - [ ] Prioritize `SYSVOL`, `NETLOGON`, deployment, backup, IT, and application shares where present.
> - [ ] Search only in-scope locations for credentials, configuration files, scripts, and sensitive documents.
> - [ ] Download only the minimum evidence needed and approved.
> - [ ] Record the remote path, local evidence path, and access level.

> [!EXAMPLE] Transfer an explicitly approved evidence file
> ```bash
> # Download remote file to the tester's machine
> nxc smb <TARGET> -u '<USER>' -p '<PASSWORD>' \
>   --get-file '\\path\\to\\remote-file.txt' './remote-file.txt'
>
> # Upload a benign test file only if upload testing is approved
> nxc smb <TARGET> -u '<USER>' -p '<PASSWORD>' \
>   --put-file './test.txt' '\\Windows\\Temp\\test.txt'
> ```
> File-transfer syntax and path handling are protocol-specific; verify against local help and remove approved test artifacts afterward.

### LDAP queries

> [!EXAMPLE] Query a specific directory object
> ```bash
> # Specific user; request selected attributes
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' \
>   --query '(sAMAccountName=<USER_TO_QUERY>)' \
>   'sAMAccountName objectClass memberOf description'
>
> # Broad user query — save output rather than flooding the terminal
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' \
>   --query '(objectClass=user)' '*' \
>   > ldap-users.txt
> ```
> **Look for:** `description`/`info` fields, group membership, service-account naming, SPNs, account status, delegation-related attributes, and other information relevant to the authorized test.
>
> The official wiki documents `--query <LDAP_FILTER> <ATTRIBUTES>` as a raw LDAP query alternative to `ldapsearch`. Module syntax and option formatting can vary; check `nxc ldap --help` and the module options for your installed version.

---

## 5. LDAP / Active Directory Security Posture

> [!EXAMPLE] Focused checks
> ```bash
> # Users and groups
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --users
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --groups
>
> # Accounts with password-not-required flag
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --password-not-required
>
> # Objects marked for trusted delegation
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --trusted-for-delegation
>
> # adminCount=1 objects
> nxc ldap <DC> -u '<USER>' -p '<PASSWORD>' --admin-count
>
> # Discover modules available in this version
> nxc ldap -L
> ```
> **Look for:** excessive privilege, unexpected delegation, service accounts, stale privileged accounts, weakly protected descriptions, and directory permissions that exceed business need.

> [!WARNING] Treat flags as leads
> An attribute or module result is not automatically an exploitable vulnerability. Verify object context, effective permissions, prerequisites, and impact before reporting.

---

## 6. Privilege Assessment

> [!CHECK] Establish what the credential can actually do
> - [ ] Confirm the account's domain and identity.
> - [ ] Compare authentication results across in-scope hosts.
> - [ ] Distinguish ordinary authentication from local administrator or remote-command capability.
> - [ ] Review accessible shares and directory objects.
> - [ ] Check whether permitted modules expose relevant configuration or access-control weaknesses.
> - [ ] Keep separate notes for local admin, domain privilege, and service-specific permissions.

> [!ABSTRACT] Interpreting `(Pwn3d!)`
> NXC may append `(Pwn3d!)` when it identifies a high-impact access condition for a protocol. Its meaning is protocol-dependent; it is **not** proof that the account is Domain Admin or that every host is compromised.

> [!EXAMPLE] Module discovery before use
> ```bash
> # List modules for the protocol
> nxc smb -L
> nxc ldap -L
>
> # Read options for one module
> nxc smb -M <MODULE> --options
>
> # General module pattern
> nxc <PROTOCOL> <TARGET> -u '<USER>' -p '<PASSWORD>' \
>   -M <MODULE> -o KEY=value
> ```
> Never assume a module name copied from an old CME note still exists or has identical behavior in NetExec.

---

## 7. Other Protocols — Pick Based on the Ports You Found

> [!TLDR] Do not run every protocol blindly
> Use Nmap/service discovery first. Choose the matching NXC adapter and test the specific service. A valid credential for one service may not be accepted by another.

### WinRM — usually TCP/5985 or 5986

> [!EXAMPLE] Authentication and authorized validation
> ```bash
> nxc winrm <TARGET_OR_CIDR> -u '<USER>' -p '<PASSWORD>'
> ```
> **Look for:** accepted credentials, domain context, and whether the result indicates command-capable access. Confirm the target's actual WinRM port and TLS configuration.

### SSH — usually TCP/22

> [!EXAMPLE] Authentication and banner
> ```bash
> nxc ssh <TARGET_OR_CIDR> -u '<USER>' -p '<PASSWORD>'
> ```
> **Look for:** SSH banner/version, accepted identity, and whether access is limited to a restricted shell or normal account.

### MSSQL — usually TCP/1433

> [!EXAMPLE] Authentication
> ```bash
> nxc mssql <TARGET_OR_CIDR> -u '<USER>' -p '<PASSWORD>'
> ```
> **Look for:** authentication success, SQL identity/context, and permission boundaries. Do not assume successful login grants OS command execution.

### RDP — usually TCP/3389

> [!EXAMPLE] Credential validation
> ```bash
> nxc rdp <TARGET_OR_CIDR> -u '<USER>' -p '<PASSWORD>'
> ```
> **Look for:** whether credentials are accepted, NLA behavior, and whether the account can establish a remote desktop session. Screenshot options vary by version; check `nxc rdp --help`.

### FTP — usually TCP/21

> [!EXAMPLE] Authentication and file listing
> ```bash
> nxc ftp <TARGET> -u '<USER>' -p '<PASSWORD>'
> nxc ftp <TARGET> -u '<USER>' -p '<PASSWORD>' --ls
> ```
> **Look for:** anonymous access, readable files, exposed backups/configuration, and whether write access is permitted. Use `--help` for path and file-transfer options.

### WMI, VNC, NFS

> [!CHECK] Use the correct adapter
> ```bash
> nxc wmi <TARGET> -u '<USER>' -p '<PASSWORD>' --help
> nxc vnc <TARGET> --help
> nxc nfs <TARGET> --help
> ```
> **Look for:** whether the service is reachable, which authentication methods it supports, and the minimum access needed for the test. Options are not interchangeable across protocols.

---

## 8. Remote Command Execution — Verify Only When Authorized

> [!WARNING] High-impact action
> Remote command execution changes the test from authentication/enumeration to host interaction. Use only when explicitly permitted, and prefer a benign identity command to prove access. Do not use this section to bypass endpoint protection or evade monitoring.

> [!EXAMPLE] Minimal proof of access
> ```bash
> # Windows command through SMB (requires sufficient rights)
> nxc smb <TARGET> -u '<ADMIN_USER>' -p '<PASSWORD>' -x "whoami"
>
> # PowerShell command through SMB
> nxc smb <TARGET> -u '<ADMIN_USER>' -p '<PASSWORD>' -X "whoami"
>
> # WinRM command execution (if permitted and supported)
> nxc winrm <TARGET> -u '<USER>' -p '<PASSWORD>' -x "whoami"
> ```
> NXC's SMB command-execution methods include WMI, scheduled-task (`atexec`), and service-based (`smbexec`) approaches. The wiki states that NXC can fail over between methods; `--exec-method` can constrain the method. Each method can create logs or artifacts.
>
> **Record:** exact command, identity returned, host, time, privileges demonstrated, and any artifacts created. Do not attempt stealth, AMSI bypass, or credential extraction as a routine validation step.

---

## 9. NXC Database — Track Findings and Credentials

> [!ABSTRACT] CME database is not the current name
> NetExec uses its own database workflow and the `nxcdb` helper. Its workspaces and protocol databases are stored under `~/.nxc/workspaces` by default. Do not assume `cmedb`, `~/.cme`, or CME database commands are interchangeable with NXC.

> [!EXAMPLE] Start and inspect the database
> ```bash
> # Open NXC's database shell
> nxcdb
> ```
> Inside the `nxcdb` prompt:
> ```text
> help
> ```
> Use `help` in the interactive shell to list supported commands. The exact database commands can evolve, so use the installed version's help rather than copying older `cmedb` syntax.

> [!CHECK] Evidence management
> - [ ] Use separate workspaces for separate engagements when appropriate.
> - [ ] Record which credential was validated against which host and protocol.
> - [ ] Export only information required by the engagement.
> - [ ] Store credential evidence securely and limit access.
> - [ ] Remove local sensitive artifacts according to the engagement's retention requirements.

---

## 10. Fast Decision Tree

> [!CHECK] Follow the evidence
> 1. **Port/service found?** → Select the matching protocol and fingerprint it.
> 2. **No credentials?** → Check anonymous/guest behavior and exposed metadata.
> 3. **Credential available?** → Validate against the relevant service and domain.
> 4. **Authentication succeeds?** → Enumerate shares, users, groups, policies, and accessible objects.
> 5. **Privilege indicator appears?** → Verify the exact privilege and host scope; do not assume Domain Admin.
> 6. **Potential misconfiguration found?** → Confirm prerequisites and impact with the least intrusive test.
> 7. **Impact validated?** → Capture minimal evidence, document remediation, and clean up approved test artifacts.

---

## 11. Common CME → NXC Migration Traps

| Old note / assumption | Updated approach |
|---|---|
| `cme ...` | Use `nxc ...` for NetExec |
| `cmedb` | Use `nxcdb`; inspect its own `help` |
| Old CME module names | Check `nxc <protocol> -L` |
| Old module options | Check `nxc <protocol> -M <module> --options` |
| One protocol's flags work everywhere | Read `nxc <protocol> --help` |
| `(Pwn3d!)` means Domain Admin | Verify what privilege the protocol actually proved |
| SMB signing not required means relay is guaranteed | Treat it as one condition; assess the full relay path |
| Successful login means remote execution | Verify command capability separately and only when authorized |
| A copied command is guaranteed to work | Confirm the installed version, target prerequisites, and current official docs |

---

## 12. Exam / Lab Checklist

> [!CHECK] Before you leave a target
> - [ ] Service and protocol identified.
> - [ ] Hostname, domain, and relevant DNS details recorded.
> - [ ] Anonymous/guest behavior tested where appropriate.
> - [ ] Credentials validated only within scope.
> - [ ] Shares, users, groups, and password policy enumerated where permitted.
> - [ ] Sensitive file access and directory attributes reviewed.
> - [ ] Local privileges distinguished from domain privileges.
> - [ ] Any command execution validated with minimal impact and explicit authorization.
> - [ ] Evidence captured without unnecessary secret collection.
> - [ ] Temporary artifacts removed and findings written up.

> [!SUCCESS] Reporting evidence
> Record target, protocol/port, NXC version, command used, relevant output, authenticated identity, privilege demonstrated, impact, limitations, and remediation. Redact passwords, hashes, tokens, and personal data from ordinary report screenshots.

---

## Official NetExec References

- [Welcome / project overview](https://www.netexec.wiki/)
- [Selecting and using a protocol](https://www.netexec.wiki/getting-started/selecting-and-using-a-protocol)
- [Using credentials](https://www.netexec.wiki/getting-started/using-credentials)
- [Using modules](https://www.netexec.wiki/getting-started/using-modules)
- [SMB enumeration](https://www.netexec.wiki/smb-protocol/enumeration)
- [LDAP queries](https://www.netexec.wiki/ldap-protocol/query-ldap)
- [Remote command execution](https://www.netexec.wiki/smb-protocol/command-execution/execute-remote-command)
- [Database usage](https://www.netexec.wiki/getting-started/database-general-usage)

> [!ABSTRACT] Core principle
> **NXC is an automation layer, not a substitute for enumeration.** Identify the service, establish the access level, inspect the result, and let each confirmed finding determine the next step.
