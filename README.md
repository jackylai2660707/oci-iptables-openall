# OCI Iptables Open-All

Open all IPv4 and IPv6 traffic on a fresh Ubuntu/Debian Oracle Cloud instance and persist the result across reboots.

## What it does

- installs `iptables`, `iptables-persistent`, and `netfilter-persistent`
- sets `INPUT`, `FORWARD`, and `OUTPUT` default policies to `ACCEPT`
- flushes existing `iptables` and `ip6tables` rules
- saves the permissive rules to `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6`

## Scope

This project only changes host-level firewall rules. It does not manage OCI VCN security lists or NSGs.

## Warning

This opens all ports and all protocols at the host firewall layer. Use it only when that is the intended state for the machine.

If the host is already running Docker or custom firewall automation, flushing rules may disrupt that setup. This repo is meant for new machine bootstrap.

## Usage

```bash
git clone https://github.com/jackylai2660707/oci-iptables-openall.git
cd oci-iptables-openall
sudo bash scripts/init-open-firewall.sh
```

## Verify

```bash
sudo iptables -S
sudo ip6tables -S
sudo cat /etc/iptables/rules.v4
sudo cat /etc/iptables/rules.v6
systemctl status netfilter-persistent --no-pager
```

Expected result:

- `INPUT`, `FORWARD`, and `OUTPUT` are `ACCEPT`
- no restrictive host firewall rules remain
- `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6` exist

## Notes

- target OS: Ubuntu/Debian
- requires root
- designed for OCI, but works on other Ubuntu/Debian hosts too
