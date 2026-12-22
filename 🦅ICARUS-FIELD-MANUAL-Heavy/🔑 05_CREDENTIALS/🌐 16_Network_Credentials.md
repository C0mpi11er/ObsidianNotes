#  Network Traffic Credential Hunting
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ CREDS_HUB]]

> [!TLDR]
> **WHEN:** Analyzing packet captures (PCAP) or live network traffic for legacy, misconfigured, or unencrypted protocols transmitting credentials in cleartext.
>
> **FLOW:** CAPTURE TRAFFIC → FILTER PROTOCOLS (HTTP/FTP/SNMP) → FOLLOW TCP STREAMS → DECODE/EXTRACT (Pcredz/Wireshark)
>
> **PRIMARY CHECKS:** `http.authorization`, `ftp.request.command == "PASS"`, `snmp`, `Pcredz`, base64 decoding
>
> **GOAL:** Extract cleartext credentials, NTLM hashes, or sensitive data (e.g., credit cards, community strings) from unencrypted network communications to facilitate lateral movement or system compromise.

---

## 🎯 OBJECTIVE

Intercept and analyze unencrypted network communications to extract credentials, authentication tokens, and sensitive information. While modern applications use encryption (TLS/SSL), legacy systems, misconfigured services, and test environments often still transmit credentials in cleartext, presenting high-value opportunities for credential harvesting.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Pcredz: Automated credential extraction from PCAP or live interface
python3 Pcredz.py -f capture.pcap -v -t
sudo python3 Pcredz.py -i eth0 -v

# Tshark: Command-line protocol filtering
tshark -r capture.pcap -Y "http.authorization || ftp.request.command == \"PASS\""
```

## Manual

### Wireshark Protocol Filtering
```text
# Network & Transport Layer
ip.addr == 192.168.1.100
tcp.port == 80 || tcp.port == 21 || udp.port == 161

# Protocol-Specific
http.request.method == "POST"
ftp.request.command == "USER" || ftp.request.command == "PASS"
snmp
pop || imap || smtp
```

> [!CHECK]  
> **Look for:**
> - `Authorization: Basic` headers in HTTP traffic.
> - FTP `230 Login successful` responses following `USER`/`PASS` commands.
> - SNMPv1/v2c `community` strings (e.g., `public`, `private`).
> - Base64-encoded strings in POST bodies or headers.

---

# 🧭 02 — DECISION TREE

```text
                     PCAP / LIVE TRAFFIC ACQUIRED
                          │
                          ▼
                 Run Automated Extraction (Pcredz)
                          │
                          ▼
                 Credentials Found?
                    │           │
                   YES          NO (or need deeper context)
                    │           │
                    ▼           ▼
              Decode/Verify   Manual Wireshark Filtering
              (Base64/Hash)         │
                    │               ▼
                    ▼         Filter by Protocol (HTTP/FTP/SNMP)
              Lateral Movement        │
                    │                 ▼
                    └─────► Follow TCP Stream (Right-click → Follow)
                                    │
                                    ▼
                              Search for Keywords 
                              ("password", "login", "auth")
                                    │
                                    ▼
                              Extract & Validate
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — HTTP Credential Hunting

> [!WHEN]  
> Web applications are using HTTP instead of HTTPS, or Basic Authentication is in use.

### EXPLOIT
```text
# 1. Basic Authentication
Filter: http.authorization
Action: Copy the base64 string and decode it.
Command: echo "YWRtaW46cGFzc3dvcmQ=" | base64 -d
Result: admin:password

# 2. Form-Based Authentication
Filter: http.request.method == "POST" && http contains "password"
Action: Follow the TCP stream to view the full POST body (e.g., username=admin&password=secret).

# 3. NTLM Authentication
Filter: http contains "NTLM"
Action: Locate the Type 3 Message (Authentication) to extract the NTLMv2 hash for offline cracking.
```

---

## Attack Vector 2 — FTP & Email Protocol Analysis

> [!WHEN]  
> Legacy file transfer or email systems are operating without TLS/SSL encryption.

### EXPLOIT
```text
# 1. FTP Cleartext Credentials
Filter: ftp.request.command == "USER" || ftp.request.command == "PASS"
Action: Follow the TCP stream. Look for the sequence:
  USER admin
  PASS secretpassword
  230 Login successful

# 2. POP3/SMTP Authentication
Filter: pop || smtp
Action: Follow stream to find:
  USER username
  PASS password
  +OK Login successful
  # OR SMTP AUTH LOGIN (Base64 encoded):
  334 VXNlcm5hbWU6  (Username:)
  334 UGFzc3dvcmQ6  (Password:)
```

---

## Attack Vector 3 — SNMP Community Strings

> [!WHEN]  
> Network devices (routers, switches, printers) are monitored using SNMPv1 or SNMPv2c.

### EXPLOIT
```text
# 1. Filter SNMP Traffic
Filter: snmp

# 2. Extract Community String
Action: Expand the Simple Network Management Protocol tree in the packet details.
Look for: community: "public" (Read-Only) or "private" (Read-Write).

# 3. Exploit
Use the community string with tools like `snmpwalk` to dump device configurations or routing tables.
Command: snmpwalk -v 2c -c private 192.168.1.1
```

---

## Attack Vector 4 — Automated Extraction with Pcredz

> [!WHEN]  
> You have a large PCAP file and need to quickly parse multiple protocols for credentials without manual filtering.

### EXPLOIT
```bash
# Analyze a PCAP file with verbose output and text export
python3 Pcredz.py -f demo.pcapng -v -t

# Expected Output Examples:
# [FTP Credentials Found]
# Source: 192.168.1.100:55707 → 10.0.0.50:21
# FTP User: admin
# FTP Pass: password123

# [HTTP Basic Auth Found]
# Username: testuser
# Password: secretpass

# [Credit Card Found]
# Card Number: 4532-1234-5678-9012
```

---

# 🧪 04 — VERIFICATION

After extracting credentials:

```bash
# 1. Verify FTP Credentials
ftp 10.0.0.50
# Enter extracted username and password. Look for "230 Login successful".

# 2. Verify HTTP Basic Auth
curl -u "testuser:secretpass" http://10.0.0.50/admin

# 3. Verify SNMP String
snmpwalk -v 2c -c public 192.168.1.1 sysDescr
```

> [!SUCCESS]  
> The extracted credentials successfully authenticate to the target service, or Pcredz definitively identifies a cleartext password/hash in the capture.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Passive PCAP analysis leaves no trace on the target. However, if you are capturing *live* traffic, ensure you are authorized, as promiscuous mode can sometimes be detected by advanced NIDS/EDR.

### Action
- Delete local PCAP files containing sensitive client data after the engagement.
- Clear bash history containing base64 decoding or Pcredz commands: `history -c`.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
NETWORK CREDENTIAL HUNTING
│
├── 1. Open PCAP in Wireshark → Statistics → Protocol Hierarchy
├── 2. Run Pcredz: python3 Pcredz.py -f capture.pcap -v
├── 3. Manual Filtering:
│      ├── HTTP: http.authorization OR http contains "password"
│      ├── FTP: ftp.request.command == "PASS"
│      └── SNMP: snmp
├── 4. Context: Right-click → Follow → TCP Stream
├── 5. Decode: Base64 decode HTTP Basic Auth strings
└── 6. Extract: Save credentials/hashes for lateral movement
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Wireshark Filter / Command |
|---|---|
| HTTP Basic Auth | `http.authorization` |
| HTTP Form Submissions | `http.request.method == "POST" && http contains "pass"` |
| FTP Credentials | `ftp.request.command == "PASS"` |
| SNMP Community String | `snmp` (Check packet details for `community`) |
| POP3/SMTP Auth | `pop || smtp` |
| Follow Conversation | Right-click packet → Follow → TCP Stream |
| Decode Base64 | `echo "STRING" \| base64 -d` |
| Pcredz Live Capture | `sudo python3 Pcredz.py -i eth0 -v` |
| Pcredz PCAP Analysis | `python3 Pcredz.py -f capture.pcap -v -t` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Cleartext HTTP/FTP | NIDS alerts on `USER`/`PASS` or `Authorization: Basic` | Enforce HTTPS/TLS everywhere; disable legacy protocols (FTP, Telnet). |
| SNMPv1/v2c Exposure | Traffic analysis showing `public`/`private` community strings | Upgrade to SNMPv3 with authentication and encryption (AES). |
| Live Packet Capture | ARP anomalies or promiscuous mode detection alerts | Implement port security; monitor for unauthorized sniffing tools. |
| NTLM Relay | Unusual SMB/LDAP authentication patterns | Enforce SMB signing; disable NTLMv1; implement Extended Protection. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The network is the ultimate source of truth.** Even if a system is hardened locally, a single misconfigured service transmitting credentials in cleartext can compromise the entire environment. Wireshark is your microscope, but `Pcredz` is your automated sieve. Always start with automated extraction to catch the low-hanging fruit (FTP, Basic Auth, SNMP), then use manual TCP stream following to piece together the context of complex authentication flows or form submissions.

> [!TLDR]  
> **1. Run Pcredz → 2. Filter Wireshark (HTTP/FTP/SNMP) → 3. Follow TCP Stream → 4. Decode Base64 → 5. Verify & Pivot.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ CREDS_HUB]]  ·  Manual home → [[README]]

