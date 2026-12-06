# Playbook — Ubuntu base (every Linux box)

**Use for:** sec-01, rd-01, mon-01, web-02 (if Linux), cloud-01, mail-01, bak-01, kiwix-01, lab-01, lab-02 — every Lenovo that runs Ubuntu Server. Each machine's own playbook starts after this one.  
**Not for:** fw-01/fw-02 (OPNsense), ha-01 (Home Assistant OS), nas-01 (TrueNAS).

Later (Phase 3), the Ansible base playbook on n8n-01 does stages 4–6 for you on every box. Until then, do them by hand.

| Stage | What | Time |
| --- | --- | --- |
| 1 | BIOS settings | 5 min |
| 2 | Install Ubuntu Server 24.04 LTS | 20 min |
| 3 | Fixed address on fw-01 | 5 min |
| 4 | SSH keys, no passwords | 10 min |
| 5 | Updates, time, firewall | 10 min |
| 6 | Monitoring hooks | 5 min (once mon-01 exists) |
| 7 | Backups | 10 min (once bak-01 exists) |
| 8 | Record the specs | 5 min |

---

## Stage 1 — BIOS settings

On a ThinkCentre, press **F1** at power-on for the BIOS, **F12** for the boot menu.

| Setting | Value | Why |
| --- | --- | --- |
| After Power Loss | Power On | Comes back by itself after a power cut |
| Wake on LAN | Enabled (Automatic) | n8n can wake it |
| Virtualization (VT-x / VT-d) | Leave as is | Not needed: no VMs in this plan |
| Secure Boot | On is fine for Ubuntu | Turn off only if a driver needs it |
| Boot order | Drive first, USB allowed from F12 | |
| BIOS update | Latest from Lenovo support, if easy | Fixes and better power handling |

**Done when:** the box powers itself back on when you pull and replug the power cord.

## Stage 2 — Install Ubuntu Server 24.04 LTS

1. Download the **Ubuntu Server 24.04 LTS** ISO from ubuntu.com. Write it to a USB stick with Rufus or balenaEtcher.
2. Boot from it (F12). Pick **Ubuntu Server** (not minimized).
3. **Network:** leave on DHCP for now (stage 3 fixes the address).
4. **Storage:** use the whole disk with LVM. On the summary screen, the installer often leaves part of the disk unused: select `ubuntu-lv`, **Edit**, and set its size to the maximum.
5. **Profile:** your name, the hostname from the machine table (for example `mon-01`), a username, and a password. Save the password in your password manager as `<HOSTNAME_ADMIN_PASSWORD>`.
6. **SSH:** tick **Install OpenSSH server**. If you have a GitHub account with SSH keys, you can import them here.
7. **Snaps:** tick nothing. Each playbook installs what it needs.
8. Reboot and pull the USB stick.

Missed step 4? Fix it later with:

```bash
sudo lvextend -l +100%FREE -r /dev/ubuntu-vg/ubuntu-lv
```

**Done when:** you can log in at the console and `df -h /` shows close to the whole drive.

## Stage 3 — Fixed address on fw-01

Give each server the same address every time with a DHCP reservation on fw-01, rather than typing a static IP on every box.

1. On the server: `ip -br link` and note the MAC address of the wired port (`enp…`).
2. On fw-01: **Services → DHCP** (Dnsmasq or ISC, whichever your OPNsense uses) → the VLAN's interface → add a reservation / static mapping: MAC, the IP from the [address plan](fw-01-opnsense.md#address-plan), hostname.
3. Reboot the server, or run `sudo netplan apply`.
4. Write the IP in the tracker (Machines tab) and the machine's journal.

**Done when:** `ip -br addr` shows the reserved address, and `ping <HOSTNAME>` works from your PC.

## Stage 4 — SSH keys, no passwords

On your PC (PowerShell), once:

```powershell
ssh-keygen -t ed25519 -C "<YOUR_NAME>-pc"
```

Copy the public key to the server (Windows has no `ssh-copy-id`):

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh <USER>@<SERVER_IP> "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Check `ssh <USER>@<SERVER_IP>` logs in without a password. Then turn password logins off on the server:

```bash
sudo tee /etc/ssh/sshd_config.d/10-hardening.conf >/dev/null <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
EOF
sudo systemctl restart ssh
```

The file name starts with `10-` on purpose: SSH uses the first value it reads, so this wins over Ubuntu's own `50-cloud-init.conf`.

**Done when:** from a second terminal, `ssh -o PubkeyAuthentication=no <USER>@<SERVER_IP>` is refused, and your normal `ssh` still works. Keep the first session open until this passes.

## Stage 5 — Updates, time, firewall

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y unattended-upgrades curl git htop
sudo dpkg-reconfigure -plow unattended-upgrades     # answer Yes
sudo timedatectl set-timezone <YOUR_TIMEZONE>       # e.g. America/Toronto
sudo ufw allow OpenSSH
sudo ufw enable
```

Each machine's playbook opens only the extra ports it needs.

**Done when:** `sudo ufw status` shows only OpenSSH allowed, and `timedatectl` shows your time zone with "System clock synchronized: yes".

## Stage 6 — Monitoring hooks (once mon-01 exists)

```bash
sudo apt install -y prometheus-node-exporter
sudo ufw allow from <MON_01_IP> to any port 9100 proto tcp
```

Then:

- Add the Beszel agent ([mon-01 playbook, stage 5](mon-01-monitoring.md#stage-5--beszel)).
- Add the box to Uptime Kuma (ping) and to Prometheus's targets on mon-01.

**Done when:** the box shows up green in Uptime Kuma and in Beszel.

## Stage 7 — Backups (once bak-01 exists)

Follow [bak-01 stage 3: add a Linux client](bak-01-borg.md#stage-3--add-a-linux-client-repeat-per-box). Every Linux box backs up at least `/etc` and its app's data folder.

**Done when:** `sudo borgmatic list` on the box shows last night's archive.

## Stage 8 — Record the specs

```bash
curl -fsSLO https://raw.githubusercontent.com/Draconis-Knight/homelab/main/scripts/get-specs.sh
sudo bash get-specs.sh
```

Paste the output into the box's row on the tracker's System Specs tab, and add a dated entry to its journal.

**Done when:** the System Specs row is filled in and the journal has a "Base install done" entry.
