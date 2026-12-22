# 🎯 MITRE ATT&CK — INDEX
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

> [!TLDR]
> A map from ATT&CK tactics/techniques to where they live in this manual. Use it to speak the blue team's language in reports, and to find the note for a technique by its ATT&CK name. This is an index, not a how-to — each row points to the deep note.

---

## 🔭 Reconnaissance / Discovery (TA0043 / TA0007)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Active Scanning | T1595 | [[🗂️ RECON_HUB]] · [[🚪 02_Port_Discovery]] |
| Gather Victim Identity (emails) | T1589 | [[🌐 06_OSINT]] |
| Account Discovery (domain) | T1087 | [[👥 02_User_Enumeration]] |
| Network Service Discovery | T1046 | [[🗂️ ENUM_HUB]] |
| Permission Groups Discovery | T1069 | [[👥 03_Group_Enumeration]] · [[🩸 12_BloodHound]] |

## 🚪 Initial Access / Execution (TA0001 / TA0002)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Exploit Public-Facing App | T1190 | [[🗂️ WEB_HUB]] · [[🗂️ APPS_HUB]] |
| Command & Scripting Interpreter | T1059 | [[🔄 00_Shell_Workflow]] |
| Server Software Component (web shell) | T1505.003 | [[🕸️ 03_Web_Shells]] |

## 🔑 Credential Access (TA0006)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Kerberoasting | T1558.003 | [[🍖 11_Kerberoasting]] |
| AS-REP Roasting | T1558.004 | [[🍖 10_ASREP_Roasting]] |
| LLMNR/NBT-NS Poisoning | T1557.001 | [[🕸️ 16_LLMNR_NBTNS]] |
| Brute Force / Password Spraying | T1110 | [[💦 09_Password_Spraying]] |
| OS Credential Dumping (LSASS/NTDS/SAM) | T1003 | [[🏰 12_NTDS]] · [[🪟 06_Windows_Credentials]] |
| Unsecured Credentials (files/history) | T1552 | [[02_Credential_Hunting]] |

## 🪜 Privilege Escalation (TA0004)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Setuid/Setgid | T1548.001 | [[🆔 02_SUID]] |
| Sudo & Sudo Caching | T1548.003 | [[🦸 01_SudoRights Abuse]] |
| Access Token Manipulation | T1134 | [[🎖️ 03_Privileges]] · [[🎭 11_SeImpersonate]] |
| Hijack Execution Flow (DLL) | T1574 | [[💊 09_DLL_Hijacking]] |
| Abuse Elevation (UAC) | T1548.002 | [[🛡️ 14_UAC]] |
| Domain Policy Modification (ACL) | T1484 | [[📜 13_ACL_Abuse]] |

## 🔀 Lateral Movement (TA0008)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Pass the Hash | T1550.002 | [[🧂 13_Pass_The_Hash]] |
| Pass the Ticket | T1550.003 | [[🎟️ 14_Pass_The_Ticket]] |
| Remote Services (SMB/WinRM/RDP) | T1021 | [[🗂️ LATERAL_HUB]] |
| Use Alternate Auth Material | T1550 | [[🍘 CrackMapExec-Flow]] |

## 👑 Persistence (TA0003)
| Technique | ID | Note |
| :--- | :--- | :--- |
| Golden/Silver Ticket (forged Kerberos) | T1558.001/.002 | [[🪙 Golden-Ticket]] · [[🥈 Silver Ticket]] |
| AD persistence (AdminSDHolder etc.) | T1098 | [[🔏 Persistence]] |

## 🌉 Collection / Exfil / Command-and-Control
| Technique | ID | Note |
| :--- | :--- | :--- |
| Data from Local System | T1005 | [[05_Data_Collection]] |
| Ingress Tool Transfer | T1105 | [[🔄 _FT_Flow00]] |
| Protocol Tunnelling | T1572 | [[🔄 00_PIVOT_WORKFLOW]] |

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Reporting (map findings to ATT&CK) → [[04_Attack_Path]]  ·  Home → [[README]]
