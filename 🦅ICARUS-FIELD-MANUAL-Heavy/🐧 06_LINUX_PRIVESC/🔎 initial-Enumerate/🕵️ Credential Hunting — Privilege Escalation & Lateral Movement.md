# 🕵️ Credential Hunting — Privilege Escalation & Lateral Movement
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ LINPE_HUB]]

> [!TLDR] Linux Credential Hunting — Field Manual  
> **WHEN:** During an authorized assessment, after initial access, when searching for exposed passwords, SSH keys, database credentials, API tokens, or connection strings.
> 
> **FLOW:** ENUMERATE → IDENTIFY HIGH-VALUE PATHS → SEARCH CONFIGS/HISTORY/KEYS → VALIDATE → DOCUMENT IMPACT
> 
> **PRIMARY CHECKS:** `id` · `sudo -l` · `grep` · `find` · `cat .bash_history` · `/proc/*/environ`
> 
> **GOAL:** Identify exposed credentials that could provide access to another user, service, database, or in-scope host.
> 
> **PRIORITY:** Start with readable user files, application configuration, SSH artifacts, process environments, and backups. Expand based on findings.

---

## 🎯 OBJECTIVE

Systematically locate credential exposure across the Linux filesystem and accessible process metadata.

The aim is to identify secrets that are improperly stored or accessible to a lower-privileged account, determine their intended use, and assess the security impact without exceeding the engagement scope.

**High-value targets by system role:**

- **Web server:** `.env`, `wp-config.php`, application settings, database connection strings.
    
- **Developer workstation:** Git configuration/history, deployment scripts, cloud CLI profiles, API tokens.
    
- **Administrator account:** SSH keys, shell history, backup scripts, `sudo` configuration.
    
- **Database server:** client configuration files, service environment variables, backup dumps.
    
- **General Linux host:** readable home directories, process environments, logs, archives, and temporary files.
    

> [!WARNING] Scope and evidence  
> Treat passwords, private keys, hashes, session tokens, and database dumps as sensitive evidence. Validate only against authorized users and services. Avoid printing secrets into shared terminal logs or copying them into reports.

---

# 🔎 01 — DISCOVERY & CONTEXT

## 1.1 Establish the current user context

> [!INFO] Why this matters  
> Credential visibility depends on your current identity, group memberships, filesystem permissions, process ownership, and available privileges.

> [!EXAMPLE] Identity and privilege enumeration
> 
> ```
> id
> whoami
> groups
> hostname
> pwd
> ```
> 
> ```
> # Check permitted sudo operations
> sudo -l
> 
> # Current shell and home directory
> printf 'USER=%s\nHOME=%s\nSHELL=%s\n' "$USER" "$HOME" "$SHELL"
> ```
> 
> ```
> # Identify the operating system
> cat /etc/os-release
> uname -a
> ```

> [!CHECK] Record
> 
> - Current username, UID, GID, and supplementary groups.
>     
> - Whether `sudo` permits specific commands.
>     
> - Home directory and shell.
>     
> - Operating system and host role.
>     
> - Whether the session is local, SSH, container-based, or service-based.
>     

## 1.2 Identify users and accessible home directories

> [!EXAMPLE] Enumerate local account metadata
> 
> ```
> getent passwd
> ```
> 
> ```
> # List home directories and their permissions
> ls -la /home/
> ls -ld /root 2>/dev/null
> ```
> 
> ```
> # Find directories and files accessible to your current user
> find /home -maxdepth 3 -type f -readable 2>/dev/null
> ```

> [!NOTE] Interpretation  
> `/etc/passwd` contains account metadata, not normally plaintext passwords. Password hashes are generally stored in `/etc/shadow`, which is restricted on properly configured systems. Do not assume another user's home directory is readable simply because it exists.

## 1.3 Establish service and application context

> [!EXAMPLE] Identify running services and listening ports
> 
> ```
> ps auxww
> ```
> 
> ```
> ss -lntup 2>/dev/null
> ```
> 
> ```
> systemctl --type=service --state=running 2>/dev/null
> ```

> [!CHECK] Look for
> 
> - Web servers such as Apache or Nginx.
>     
> - Database services such as MySQL, MariaDB, or PostgreSQL.
>     
> - Application processes running under dedicated service accounts.
>     
> - Deployment directories under `/var/www`, `/opt`, `/srv`, and `/usr/local`.
>     
> - Service launch arguments or configuration paths that indicate where secrets might be stored.
>     

---

# 🧭 02 — DECISION TREE

> [!ABSTRACT] Follow the highest-value evidence first.

```
                 INITIAL ACCESS
                       |
                       v
              Enumerate User & Host
                       |
                       v
             Identify Running Services
                       |
          +------------+-------------+
          |            |             |
          v            v             v
      Web / App      Developer     Admin / Host
          |            |             |
          v            v             v
      .env, PHP     Git, scripts   SSH, history
      DB configs    API tokens     backups
          |            |             |
          +------------+-------------+
                       |
                       v
                Search Accessible
                Files & Directories
                       |
                       v
              Identify Candidate Secret
                       |
                       v
              Validate Within Scope
                       |
                       v
             Assess Access & Impact
                       |
                       v
              Document / Remediate
```

> [!SUCCESS] Decision rule  
> A matching filename or keyword is only a lead. Confirm the file is readable, determine what the artifact represents, and establish whether it grants access before claiming a successful credential finding.

---

# 💥 03 — CREDENTIAL DISCOVERY

## Attack Vector 1 — Automated enumeration

> [!INFO] WHEN  
> You want a broad initial review of common Linux privilege-escalation and credential-exposure indicators.

> [!EXAMPLE] Run LinPEAS in an authorized lab
> 
> ```
> ./linpeas.sh
> ```
> 
> If your approved version supports the `-a` option:
> 
> ```
> ./linpeas.sh -a
> ```

> [!NOTE] Review results  
> Prioritize findings related to:
> 
> - Writable or readable configuration files.
>     
> - Secrets embedded in application files.
>     
> - SSH key locations and permissions.
>     
> - Process environment variables.
>     
> - Backup files and deployment scripts.
>     
> - Service accounts and privileged execution paths.
>     

> [!WARNING] Avoid filtering away useful context  
> Piping the complete output through `grep` may hide surrounding details or important findings. Save results only in the approved evidence location, protect the output, and review the relevant sections in context.

---

## Attack Vector 2 — Search for plaintext secrets

> [!INFO] WHEN  
> You suspect passwords, tokens, API keys, or connection strings are hardcoded in accessible files.

### 2.1 Search high-value directories first

> [!EXAMPLE] Targeted keyword search
> 
> ```
> grep -rInI -E \
> 'password|passwd|pwd|secret|api[_-]?key|token|client_secret|connection_string' \
> /home /var/www /opt /srv 2>/dev/null
> ```

> [!NOTE] Switch reference
> 
> - `-r` — recursive search.
>     
> - `-I` — ignore binary files.
>     
> - `-n` — include line numbers.
>     
> - `-i` — case-insensitive matching.
>     
> - `-E` — extended regular expressions.
>     

> [!WARNING] Secret output  
> This command can print actual credential values. Use it only in an approved environment and avoid saving unredacted output to shared logs or notes.

### 2.2 Find likely configuration files

> [!EXAMPLE] Search application directories
> 
> ```
> find /var/www /opt /srv /home -type f \
> \( -name '.env' \
> -o -name 'wp-config.php' \
> -o -name 'config.php' \
> -o -name 'settings.py' \
> -o -name 'application.properties' \
> -o -name 'web.config' \
> -o -name '*.cnf' \) \
> -readable -print 2>/dev/null
> ```

> [!CHECK] Inspect candidate files
> 
> - Is the file readable by your current user?
>     
> - Does it contain credentials, or only references to environment variables?
>     
> - Is the secret associated with a development, test, or production environment?
>     
> - Does the application still use the configuration?
>     
> - Is the credential scoped to one service or reused elsewhere?
>     

### 2.3 Search database configuration locations

> [!EXAMPLE] Locate likely database configuration files
> 
> ```
> find /etc /var/www /opt /srv -type f \
> \( -name 'my.cnf' \
> -o -name '*.cnf' \
> -o -name 'pg_service.conf' \
> -o -name '.pgpass' \
> -o -name 'application.properties' \) \
> -readable -print 2>/dev/null
> ```

> [!NOTE] Common locations
> 
> - MySQL/MariaDB configuration: `/etc/mysql/`, `/etc/my.cnf`.
>     
> - PostgreSQL client configuration: `~/.pgpass`, `~/.pg_service.conf`, depending on setup.
>     
> - Web application configuration: `/var/www/`, `/opt/`, `/srv/`.
>     
> - Environment files: application-specific deployment directories.
>     

---

## Attack Vector 3 — SSH keys and connection artifacts

> [!INFO] WHEN  
> You suspect a user or service account has stored SSH keys or a history of connecting to other systems.

### 3.1 Locate private-key candidates

> [!EXAMPLE] Search common key filenames
> 
> ```
> find /home /root /opt /srv -type f \
> \( -name 'id_rsa' \
> -o -name 'id_ed25519' \
> -o -name 'id_ecdsa' \
> -o -name 'id_dsa' \
> -o -name 'identity' \) \
> -readable -print 2>/dev/null
> ```

> [!EXAMPLE] Find other files that may contain SSH keys
> 
> ```
> find /home /root /opt /srv -type f -readable \
> \( -path '*/.ssh/*' -o -iname '*ssh*key*' \) \
> -print 2>/dev/null
> ```

> [!CHECK] Inspect metadata before opening a key
> 
> ```
> ls -la /home/*/.ssh/ 2>/dev/null
> stat /path/to/candidate_key
> file /path/to/candidate_key
> ```
> 
> ```
> # Display the public-key fingerprint for a private key
> ssh-keygen -lf /path/to/private_key
> ```
> 
> `ssh-keygen -lf` may require a usable key file and suitable permissions. It identifies key metadata; it does not prove the key is authorized for any particular account.

### 3.2 Identify known hosts and SSH configuration

> [!EXAMPLE] Inspect SSH connection metadata
> 
> ```
> find /home /root -type f \
> \( -path '*/.ssh/known_hosts' \
> -o -path '*/.ssh/config' \) \
> -readable -print 2>/dev/null
> ```
> 
> ```
> # Current user's SSH configuration, if present
> cat ~/.ssh/config 2>/dev/null
> ```
> 
> ```
> # Inspect known-host metadata without exposing unrelated secrets
> ssh-keygen -F hostname -f ~/.ssh/known_hosts
> ```

> [!NOTE] Important distinctions
> 
> - `known_hosts` records host-key information; it does not contain user passwords.
>     
> - `authorized_keys` lists public keys permitted to authenticate to an account.
>     
> - A private key may be passphrase-protected or no longer authorized.
>     
> - A discovered hostname is not permission to connect to it.
>     

---

## Attack Vector 4 — Shell history and process environments

> [!INFO] WHEN  
> A user may have typed a secret into a command, or a running service may receive sensitive values through its environment.

### 4.1 Search shell history files

> [!EXAMPLE] Locate accessible shell history
> 
> ```
> find /home /root -maxdepth 3 -type f \
> \( -name '.bash_history' \
> -o -name '.zsh_history' \
> -o -name '.python_history' \
> -o -name 'fish_history' \) \
> -readable -print 2>/dev/null
> ```
> 
> ```
> # Search history files for potentially sensitive commands
> grep -iEn \
> 'password|passwd|token|secret|mysql|psql|sshpass|Authorization:' \
> ~/.bash_history ~/.zsh_history 2>/dev/null
> ```

> [!WARNING] History limitations
> 
> - A history file may not contain commands from the current session.
>     
> - Some shells write history only when the session exits.
>     
> - Commands may have been excluded or history may be disabled.
>     
> - A matching command does not prove the credential remains valid.
>     
> 
> Do not reproduce discovered secrets in your notes or terminal transcript.

### 4.2 Inspect process environment metadata

> [!EXAMPLE] Identify accessible process environments
> 
> ```
> for envfile in /proc/[0-9]*/environ; do
>     [ -r "$envfile" ] || continue
>     printf '%s\n' "$envfile"
> done 2>/dev/null
> ```

> [!EXAMPLE] Search readable environments for secret-related variable names
> 
> ```
> for envfile in /proc/[0-9]*/environ; do
>     [ -r "$envfile" ] || continue
>     tr '\0' '\n' < "$envfile" 2>/dev/null |
>         cut -d= -f1 |
>         grep -qiE 'pass|secret|token|api[_-]?key|credential' &&
>         printf 'Candidate process: %s\n' "$envfile"
> done
> ```

> [!NOTE] Why this method is useful  
> Linux exposes process metadata under `/proc`, subject to ownership, permissions, kernel configuration, and security controls. Environment variables can contain database passwords, cloud tokens, and application secrets.
> 
> The example reports candidate process paths based on variable **names**, not secret values. Inspect specific processes only when authorized.

### 4.3 Review application and service logs

> [!EXAMPLE] Identify likely log files
> 
> ```
> find /var/log -type f -readable -print 2>/dev/null
> ```
> 
> ```
> # Search selected text logs for authentication-related indicators
> grep -rInI -E 'password|token|authorization|connection refused|authentication failed' \
> /var/log 2>/dev/null | head -n 30
> ```

> [!WARNING] Log hygiene  
> Logs can contain session identifiers, email addresses, access tokens, or request headers. Use targeted searches and redact sensitive fields before recording evidence.

---

## Attack Vector 5 — Backups, archives, and database dumps

> [!INFO] WHEN  
> You suspect outdated configuration copies, database exports, deployment bundles, or forgotten backups are readable.

### 5.1 Locate backup artifacts

> [!EXAMPLE] Search common backup locations
> 
> ```
> find /var/backups /opt /srv /home -type f \
> \( -iname '*.bak' \
> -o -iname '*.backup' \
> -o -iname '*.old' \
> -o -iname '*.sql' \
> -o -iname '*.sql.gz' \
> -o -iname '*.tar.gz' \
> -o -iname '*.tgz' \
> -o -iname '*.zip' \) \
> -readable -print 2>/dev/null
> ```

> [!EXAMPLE] Inspect archive metadata
> 
> ```
> file /path/to/archive
> ls -lh /path/to/archive
> ```
> 
> ```
> # List archive contents without extracting them
> tar -tzf /path/to/backup.tar.gz
> unzip -l /path/to/backup.zip
> ```

### 5.2 Inspect database artifact names

> [!EXAMPLE] Locate likely database files
> 
> ```
> find /var/backups /var/lib /opt /srv /home -type f \
> \( -iname '*.sql' \
> -o -iname '*.sql.gz' \
> -o -iname '*.sqlite' \
> -o -iname '*.sqlite3' \
> -o -iname '*.db' \) \
> -readable -print 2>/dev/null
> ```

> [!CHECK] What to establish
> 
> - Is the file an actual database or merely a filename match?
>     
> - Does it contain credentials, password hashes, or sensitive records?
>     
> - Is it current or an obsolete backup?
>     
> - Who can read it, and is that access justified?
>     
> - Can the finding be demonstrated without exporting unnecessary sensitive data?
>     

> [!WARNING] Do not overwrite or extract blindly  
> Review archive contents first. Use an approved temporary workspace if extraction is necessary, and preserve the original evidence. Avoid extracting untrusted archives as root.

---

# 🧪 04 — VALIDATION & IMPACT

> [!TLDR] Discovery is not validation  
> A credential-like string or private key is a **candidate finding**. Establish its purpose, scope, and validity using the least intrusive authorized test.

## 4.1 Validate the credential type

> [!CHECK] Checklist
> 
> - Identify whether the artifact is a password, SSH key, token, or database credential.
>     
> - Identify the owning user, application, or service where possible.
>     
> - Check file permissions and relevant configuration references.
>     
> - Determine whether the secret may be stale or environment-specific.
>     
> - Confirm that the intended service or account is in scope.
>     
> - Avoid exposing the secret in logs, screenshots, or reports.
>     

## 4.2 Local user context

> [!EXAMPLE] Check the current effective identity
> 
> ```
> id
> whoami
> ```
> 
> ```
> # Review the account's permitted sudo commands
> sudo -l
> ```

> [!NOTE] Do not assume password reuse  
> Finding a password associated with one application does not establish that it works for a Linux account. Test account authentication only where permitted and avoid repeated attempts that could lock an account.

## 4.3 SSH key validation

> [!EXAMPLE] Review key metadata and passphrase requirements
> 
> ```
> ssh-keygen -lf /path/to/private_key
> ```
> 
> If an authorized test requires SSH authentication, use the approved account and in-scope endpoint. Do not use a discovered key against other hosts merely because their names appear in `known_hosts`.

> [!WARNING] Permissions are not authorization  
> Changing a copied key's permissions may satisfy the SSH client's local file-permission checks, but it does not establish ownership, authorization, or that the remote account accepts the key.

## 4.4 Database validation

> [!EXAMPLE] Check available client tooling
> 
> ```
> command -v mysql
> command -v mariadb
> command -v psql
> ```
> 
> Use the engagement's approved credential-handling method to test a discovered database account against an in-scope service. Avoid embedding plaintext passwords in shell commands because they may be captured by history, process listings, or monitoring systems.

> [!SUCCESS] Impact confirmation  
> Record the account or service accessed, the minimum evidence necessary to prove access, and the security impact. Do not extract unrelated data merely to strengthen a finding.

---

# 🧹 05 — CLEANUP & EVIDENCE HANDLING

> [!WARNING] Preserve forensic integrity  
> Do not clear shell history, alter system logs, or delete evidence to hide activity. Cleanup must follow the rules of engagement and the system owner's instructions.

## 5.1 Review temporary artifacts

> [!EXAMPLE] Identify your current temporary workspace
> 
> ```
> printf 'TMPDIR=%s\n' "${TMPDIR:-/tmp}"
> ```
> 
> ```
> # Review files created in your designated assessment workspace
> ls -la /path/to/approved/workspace
> ```

## 5.2 Close out responsibly

> [!CHECK] Cleanup checklist
> 
> - Remove temporary copies only when explicitly permitted.
>     
> - Preserve original files and required evidence.
>     
> - Store sensitive artifacts in the approved evidence repository.
>     
> - Redact passwords, keys, tokens, and personal information.
>     
> - Record any temporary changes or files created.
>     
> - Coordinate credential rotation or revocation with the owner.
>     
> - Confirm cleanup when required by the engagement.
>     

> [!NOTE] Credential remediation  
> If a secret has been exposed, deleting the visible file may not be sufficient. Rotate or revoke the secret, check relevant access logs, and remove other copies from repositories, backups, or deployment systems where appropriate.

---

# 🗺️ 06 — EXAM MENTAL MODEL

> [!ABSTRACT] Linux Credential Hunting Flow
> 
> ```
> CREDENTIAL HUNTING
> |
> +-- 1. CONTEXT
> |   +-- id / groups
> |   +-- sudo -l
> |   +-- ps auxww / ss -lntup
> |
> +-- 2. CONFIGURATION
> |   +-- .env / wp-config.php
> |   +-- Database / application configs
> |   +-- Deployment scripts
> |
> +-- 3. SSH
> |   +-- Private-key candidates
> |   +-- known_hosts / SSH config
> |   +-- Permissions and authorization
> |
> +-- 4. HISTORY / PROCESSES
> |   +-- .bash_history / .zsh_history
> |   +-- /proc/*/environ
> |   +-- Application logs
> |
> +-- 5. BACKUPS
> |   +-- .bak / .old / .tar.gz
> |   +-- .sql / .sqlite / .db
> |
> +-- 6. VALIDATE & DOCUMENT
>     +-- Confirm artifact type
>     +-- Test only in scope
>     +-- Record minimum evidence
> ```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Identify user and groups|`id`|
|Review sudo permissions|`sudo -l`|
|Identify services|`ps auxww`|
|Search for likely secrets|`grep -rInI -E 'password|secret|token' /home /var/www /opt 2>/dev/null`|
|Find web configs|`find /var/www /opt -type f \( -name '.env' -o -name 'wp-config.php' \) -readable -print 2>/dev/null`|
|Find SSH keys|`find /home /root /opt -type f \( -name 'id_rsa' -o -name 'id_ed25519' \) -readable -print 2>/dev/null`|
|Locate history files|`find /home /root -maxdepth 3 -type f -name '.*history' -readable -print 2>/dev/null`|
|Inspect process environments|`ls /proc/[0-9]*/environ 2>/dev/null`|
|Find backups|`find /var/backups /opt /srv -type f \( -iname '*.bak' -o -iname '*.sql' -o -iname '*.tar.gz' \) -readable -print 2>/dev/null`|
|Inspect archive contents|`tar -tzf /path/to/backup.tar.gz`|
|Identify key fingerprint|`ssh-keygen -lf /path/to/private_key`|

> [!TIP] Exam efficiency  
> Begin with `id`, `sudo -l`, running services, and application context. Search likely directories next, then examine SSH artifacts, history, process metadata, and backups based on what you discover.

---

# 🛡️ 08 — DEFENSIVE NOTES

|Exposure|Detection / Mitigation|
|---|---|
|Plaintext application configuration|Secret scanning, restrictive file permissions, managed secret stores, credential rotation|
|SSH private-key exposure|Restrict key access, use passphrases and an SSH agent, rotate compromised keys, audit authorized keys|
|Secrets in shell history|Avoid passing passwords in command arguments; use interactive prompts and approved secret-handling tools|
|Sensitive process environments|Minimize secret exposure, restrict process inspection, use service-specific secret management|
|Logs containing tokens|Redact sensitive headers and parameters; restrict log access and retention|
|Accessible backups and database dumps|Encrypt backups, restrict permissions, monitor access, remove obsolete copies securely|
|Reused passwords or tokens|Unique credentials, least privilege, short-lived tokens, revocation and rotation|
|Excessive service permissions|Dedicated service accounts, least privilege, restricted writable paths, regular permission reviews|

> [!INFO] Detection perspective  
> Credential hunting may appear as broad filesystem traversal, access to unusual configuration files, reads of other users' histories, or inspection of process metadata. Correlate process identity, access patterns, service context, and authentication events rather than treating one command as conclusive evidence.

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT] The vulnerability is not simply that a file exists.
> 
> The risk comes from **sensitive credentials being exposed to an unauthorized user, stored insecurely, or left valid after exposure**.
> 
> - **Web server:** inspect application configuration and database connection settings.
>     
> - **Developer machine:** inspect source, deployment artifacts, and token storage.
>     
> - **Administrator context:** inspect SSH configuration, history, and backup scripts.
>     
> - **Running service:** examine accessible process metadata and environment-variable names.
>     
> - **Every finding:** establish the source, intended use, permissions, validity, and impact.
>     

> [!TLDR] Final workflow  
> **ENUMERATE → SEARCH → CLASSIFY → VALIDATE IN SCOPE → DOCUMENT → REMEDIATE**
> 
> Find the credential exposure, prove the risk with minimum necessary access, and preserve evidence responsibly.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ LINPE_HUB]]  ·  Manual home → [[README]]

