# 08 — RPC Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ ENUM_HUB]]

> [!TLDR]
> **WHEN:** Port 135 (MSRPC) or 445 (SMB/RPC over SMB) is open.
>
> **FLOW:** BIND → ENUMERATE DOMAINS → LIST USERS/GROUPS → QUERY POLICIES
>
> **PRIMARY CHECKS:** `rpcclient`, `crackmapexec`, `impacket-lookupsid`
>
> **GOAL:** Extract valid usernames, group memberships, and password policies to facilitate password spraying and lateral movement.

---

## 🎯 OBJECTIVE

Leverage the Remote Procedure Call (RPC) service to query the Security Account Manager (SAM) and Local Security Authority (LSA). This is often more reliable than SMB enumeration for extracting user lists (RID cycling) and domain trust information.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Nmap RPC Scripts
nmap -p 135,445 --script msrpc-enum,rpc-grind,rpcinfo 172.16.5.25 -oA rpc_enum

# CrackMapExec (RPC Info)
crackmapexec smb 172.16.5.25 -u '' -p '' --users
```

## Manual

### Null Session Bind

```bash
# Connect via RPCClient (Null Session)
rpcclient -U "" -N 172.16.5.25

# If that fails, try with a valid low-priv user
rpcclient -U "user%password" 172.16.5.25
```

> [!CHECK]  
> **Look for:**
> - `NT_STATUS_OK` (Successful bind).
> - `NT_STATUS_ACCESS_DENIED` (Restricted).
> - Domain Name and SID (Security Identifier).

---

# 🧭 02 — DECISION TREE

```text
                     RPC PORT OPEN
                          │
                          ▼
                 Null Session Bind?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Enum Domains    Try Valid Creds
              (querydominfo)  │
                    │         FAIL
                    ▼           │
              Enum Users      Check SMB Enum
              (enumdomusers)    │
                    │         FAIL
                    ▼           │
              RID Cycling     Move On
              (lookupsid)
                    │
                    ▼
              Query Groups
              (enumdomgroups)
                    │
                    ▼
              Password Policy
              (getdompwinfo)
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — User & Group Enumeration

> [!WHEN]  
> You have successfully bound to the RPC service.

### CHECK

```bash
rpcclient $> srvinfo
# Returns OS version and server type

rpcclient $> enumdomains
# Returns domain names and SIDs
```

### EXPLOIT

```bash
# List all domain users
rpcclient $> enumdomusers
# Output: user:[admin] rid:[0x1f4]

# List all domain groups
rpcclient $> enumdomgroups
# Output: group:[Domain Admins] rid:[0x200]

# Get details for a specific user
rpcclient $> queryuser 0x1f4
# Returns: Full Name, Description, Password Last Set, etc.
```

### NEXT

Use the list of users for **Password Spraying**.

---

## Attack Vector 2 — RID Cycling (Brute Force Users)

> [!WHEN]  
> `enumdomusers` is restricted, but you can query specific RIDs.

### CHECK

```bash
# Test if lookupsid works
rpcclient $> lookupsid 500
```

### EXPLOIT

```bash
# Impacket Lookupsid (Automated RID Brute)
impacket-lookupsid ''@172.16.5.25 500 1100

# Manual Loop (if tools fail)
for i in $(seq 500 1100); do
    rpcclient -N -U "" 172.16.5.25 -c "lookupsid $i" | grep -v "unknown"
done
```

> [!WARNING]  
> RIDs usually start at 1000 for local users and 1100+ for domain users in newer Windows versions, but 500-1100 is the standard range for built-in accounts.

---

## Attack Vector 3 — Password Policy Extraction

> [!WHEN]  
> You want to know lockout thresholds before spraying passwords.

### EXPLOIT

```bash
rpcclient $> getdompwinfo
# Returns:
# min_password_length: 7
# password_properties: 0x00000001 (Complexity)
# lockout_duration: 30 mins
# lockout_threshold: 5 attempts
```

### NEXT

Adjust your **Password Spraying** strategy to stay below the lockout threshold.

---

## Attack Vector 4 — Share & Printer Enumeration via RPC

> [!WHEN]  
> SMB enumeration was inconclusive.

### EXPLOIT

```bash
rpcclient $> netshareenumall
# Lists all shares and their paths

rpcclient $> netprintqenum
# Lists installed printers (often reveals driver paths or hostnames)
```

---

# 🧪 04 — VERIFICATION

After enumeration:

```bash
# Verify user list format
cat users.txt
# Expected: admin, guest, krbtgt, etc.

# Verify group membership
rpcclient $> querygroupmem 0x200
# Lists members of Domain Admins
```

> [!SUCCESS]  
> You have a validated list of usernames and knowledge of the password policy.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> RPC queries are read-only and generally leave no trace, but avoid excessive noise.

### Action
- No cleanup required for read operations.
- Close RPC connections gracefully.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
RPC ENUMERATION
│
├── Bind (rpcclient -N)
├── Enum Domains (srvinfo/enumdomains)
├── Enum Users (enumdomusers)
├── RID Cycling (lookupsid/impacket)
├── Get Policy (getdompwinfo)
└── Feed into Password Spray
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Bind RPC|`rpcclient -U "" -N 172.16.5.25`|
|Server Info|`rpcclient $> srvinfo`|
|List Users|`rpcclient $> enumdomusers`|
|List Groups|`rpcclient $> enumdomgroups`|
|User Details|`rpcclient $> queryuser <RID>`|
|RID Cycle|`impacket-lookupsid ''@172.16.5.25 500 1100`|
|Password Policy|`rpcclient $> getdompwinfo`|
|List Shares|`rpcclient $> netshareenumall`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Attack Vector|Detection|Mitigation|
|---|---|---|
|Null Session|Anonymous RPC binds|Restrict anonymous access to SAM/LSA|
|RID Cycling|High volume lookupsid requests|Disable "Everyone" permissions on SID translation|
|Policy Enum|getdompwinfo queries|Hide policy details from unauthenticated users|
|Group Enum|enumdomgroups queries|Restrict domain group visibility|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **RPC is the engine behind Active Directory.** While SMB gives you files, RPC gives you the *structure* of the domain: who exists, what groups they’re in, and how strict the passwords are.

> [!TLDR]  
> **1. Bind → 2. Enum Users/Groups → 3. RID Cycle → 4. Get Policy → 5. Spray Passwords.**

---

Next: **09_LDAP**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ ENUM_HUB]]  ·  Manual home → [[README]]

