# installing Qemu
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]

Setting up QEMU and KVM on CachyOS is an awesome move—since CachyOS comes with performance-tuned kernels (like linux-cachyos), your virtual machines will run with incredibly low latency and near-native speeds.

Because CachyOS is based on Arch Linux, setting up the virtualization stack requires installing the right packages, enabling the system services, and adding your user account to the correct permissions groups so things don't break.

## The Installation Steps

**1.Update Your System:**1-2 min.

Before installing virtualization packages, make sure your core system and performance repositories are fully up to date:

Bash

bash

sudo pacman -Syu

sudo pacman -Syu

```
  
  
    Install the full QEMU package along with the Virtual Machine Manager (Virt-Manager) GUI, networking utilities, and software TPM (required if you plan on running Windows 11):
    
```

bash

Bash

```
    sudo pacman -S qemu-full virt-manager swtpm dnsmasq vde2 bridge-utils openbsd-netcat libguestfs iptables-nft
    sudo pacman -S qemu-full virt-manager swtpm dnsmasq vde2 bridge-utils openbsd-netcat libguestfs iptables-nft
    
    
```

**2.Configure the Network Backend:**30 seconds.

Libvirt requires a specific firewall backend structure to route internet to your guests properly. Force libvirt to use iptables by dropping this config line:

Bash

bash

echo 'firewall_backend = "iptables"' | sudo tee -a /etc/libvirt/network.conf

echo 'firewall_backend = "iptables"' | sudo tee -a /etc/libvirt/network.conf

```
  
  
    To run Virt-Manager without it asking for your root (sudo) password every single time, add your current user to the libvirt and kvm groups:
    
```

bash

Bash

```
    sudo usermod -aG libvirt,kvm $USER
    sudo usermod -aG libvirt,kvm $USER
    
    
```

**3.Enable and Start Virtualization Services:**1 min.

Tell the system to spin up the libvirt socket (which handles launching QEMU when called) and set the default virtual network to start automatically when your computer boots:

Bash

bash

sudo systemctl enable --now libvirtd.socket

sudo systemctl enable --now libvirtd.socket

sudo virsh net-autostart default

sudo virsh net-autostart default

```
  
  
    For the group permissions you just modified to actually take effect on your user profile, you must completely log out and log back in, or simply restart your computer:
    
```

bash

Bash

```
    reboot
    reboot
    
    
```

for better display
```bash
sudo apt update && sudo apt install -y spice-vdagent qemu-guest-agent
```
### Pro-Tips for "The Best" Performance on CachyOS

- **ISO and Storage Placement:** Always store your operating system .iso files and virtual disk images inside /var/lib/libvirt/images/. Placing them in your home directory or an external drive can cause strict SELinux/AppArmor/permission blocks, leading to permission denied errors when starting the VM.
    
- **Modern Chipsets:** When walking through the "New VM" wizard in Virt-Manager, make sure you check the final customization box before installing. Ensure your **Chipset** is set to Q35 and **Firmware** is set to UEFI (OVMF). Avoid the ancient i440FX or Legacy BIOS layouts unless you are virtualizing software from 15 years ago.
    
- **VirtIO Drivers:** If you are virtualizing Windows, make sure to download the **VirtIO-Win** ISO from RedHat and attach it as a secondary CD-ROM drive during the setup. Windows does not natively include QEMU's high-performance storage and network drivers, so installing them accelerates your VM significantly.
    

For a deeper look into troubleshooting common permission problems and configuring advanced setups like GPU passthrough on this specific distribution, check out this great guide on [Virtualizing on CachyOS with KVM, QEMU, and Virt-Manager](https://www.youtube.com/watch?v=75fbghKcorA) which covers optimal module loading and verification.

history conf on kali

```
# History configurations
if [[ -n "$ZELLIJ_SESSION_NAME" ]]; then
  mkdir -p ~/.zsh_histories
  HISTFILE=~/.zsh_histories/$ZELLIJ_SESSION_NAME
else
  HISTFILE=~/.zsh_history
fi
HISTSIZE=50000
SAVEHIST=50000
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_verify            # show command with history expansion to user before running it
setopt share_history          # save immediately and share between panes

# force zsh to show the complete history
alias history="history 0"

# search history across all sessions
hs() { grep -rhi -- "$1" ~/.zsh_histories ~/.zsh_history 2>/dev/null | sed 's/^: [0-9]*:[0-9]*;//' | sort -u; }
```
---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]
