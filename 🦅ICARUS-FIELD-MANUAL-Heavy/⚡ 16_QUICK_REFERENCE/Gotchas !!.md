# Gotchas !!
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

Keberos time problem 
1.sync time 
 timedatectl set-ntp off
 rdate -n $TARGET_IP
2. rerun kerb comand
OR!!!1
 #fell into kerberoasting coonstraint solved with this commands 
     #Keberos time problem
 sudo apt update
sudo apt install ntpsec-ntpdate -y

#query the domain controller
 sudo ntpdate -q 172.16.8.3
#succeeds
sudo ntpdate 172.16.8.3





for ligolo install the amd version for x86

use uname -m to know the syyste arch
..........

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

