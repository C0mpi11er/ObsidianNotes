# 🎯 Mission Control: Port & Service Enumeration

> [!TLDR] Quick Reference
> Core ports, services, protocols, and enumeration tools for OSCP target reconnaissance. Use this matrix to quickly map discovered ports to the correct tools.

## 📡 Enumeration Matrix

> [!INFO] Port & Service Mapping
> Reference this table during your enumeration phase to ensure no service is overlooked. Tools are formatted as `code` for easy copying.

| Port | Service | Protocol | Enum Tools |
| :--- | :--- | :--- | :--- |
| `21` | FTP | TCP | `ftp`, `nmap` scripts |
| `22` | SSH | TCP | `ssh-keyscan`, `hydra` |
| `25, 587` | SMTP | TCP | `nmap`, `swaks` |
| `53` | DNS | TCP/UDP | `dig`, `nslookup`, `axfr` |
| `80, 8080, 8000` | HTTP | TCP | `curl`, `wappalyzer`, `nikto` |
| `110, 995` | POP3 | TCP | `nmap`, `telnet` |
| `135, 139` | RPC/NetBIOS | TCP | `nmap-rpc`, `rpcdump` |
| `143, 993` | IMAP | TCP | `nmap`, `telnet` |
| `161, 162` | SNMP | UDP | `snmpwalk`, `snmp-check` |
| `389, 636` | LDAP | TCP | `ldapsearch`, `nmap` |
| `445` | SMB | TCP | `crackmapexec`, `smbmap`, `enum4linux` |
| `1433` | MSSQL | TCP | `mssqlclient.py`, `sqsh` |
| `3306` | MySQL | TCP | `mysql-client`, `nmap` |
| `3389` | RDP | TCP | `xfreerdp`, `nmap` |
| `5432` | PostgreSQL | TCP | `psql`, `nmap` |
| `5985, 5986` | WinRM | TCP | `evil-winrm`, `nmap` |
| `8000, 8080, 8443` | HTTP(S) | TCP | `curl`, `burp`, `nikto` |
| `8009` | AJP (Tomcat) | TCP | `tomcat-ajp-lfi` (Ghostcat CVE-2020-1938) |

---

## ✅ Actionable Workflow

> [!CHECK] Standard Operating Procedure
> - [ ] Run initial Nmap scan to identify all open ports.
> - [ ] Cross-reference open ports with the **Enumeration Matrix** above.
> - [ ] Execute the specific enumeration tools listed for each service.
> - [ ] Document all findings, banners, and harvested data.

> [!WARNING] Common Pitfalls
> - Don't forget to check for **UDP** services (like SNMP on `161` or DNS on `53`), as standard TCP scans will miss them.
> - Always check alternative HTTP ports (`8000`, `8080`, `8443`) for hidden web applications or admin panels.

> [!DONE] Next Steps
> - Move to **Web Exploitation** if HTTP/HTTPS ports are found.
> - Move to **Active Directory** if SMB (`445`), LDAP (`389`), or Kerberos (`88`) are identified.

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  Methodology → [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]]
