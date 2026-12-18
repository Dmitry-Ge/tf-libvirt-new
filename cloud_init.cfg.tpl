#cloud-config

timezone: Europe/Moscow

users:
  - default
  - name: support
    gecos: Support Team
    groups: [adm, sudo, systemd-journal]
    shell: /bin/bash
    homedir: /home/support
    no_create_home: false
    lock_passwd: false
    sudo: ALL=(ALL) NOPASSWD:ALL
    passwd: ${password}
    ssh_authorized_keys:
      - ${ssh-public-key}

ssh_pwauth: true

package_update: true
package_upgrade: false

packages:
%{ for pkg in packages ~}
  - ${pkg}
%{ endfor ~}

write_files:
  - path: /etc/modprobe.d/blacklist-wifi.conf
    content: |
      blacklist cfg80211
  - path: /etc/systemd/system/systemd-networkd-wait-online.service.d/override.conf
    content: |
      [Service]
      ExecStart=
      ExecStart=/lib/systemd/systemd-networkd-wait-online --any --timeout=5

bootcmd:
  - sed -i 's/^UMASK.*/UMASK\t\t027/' /etc/login.defs
  - mkdir -p /etc/systemd/system/systemd-networkd-wait-online.service.d
  - printf "[Service]\nExecStart=\nExecStart=/lib/systemd/systemd-networkd-wait-online --any --timeout=5\n" > /etc/systemd/system/systemd-networkd-wait-online.service.d/override.conf
  - systemctl daemon-reload

runcmd:
  - systemctl enable --now qemu-guest-agent
  - chown -R support:support /home/support

power_state:
  delay: now
  mode: reboot
  message: "Rebooting after cloud-init setup"
  timeout: 30

output:
  all: ">> /var/log/cloud-init.log"

final_message: "The system is finally up, after $UPTIME seconds"

