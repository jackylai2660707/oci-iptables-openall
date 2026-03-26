# OCI Iptables Open-All Repo Design

**Context**

The target environment is a fresh Oracle Cloud Infrastructure VM running Ubuntu/Debian. OCI VCN security rules are already configured separately, so this project only manages host-level firewall state through `iptables` and `ip6tables`.

**Goal**

Provide a public GitHub repository that can be cloned onto a new Ubuntu/Debian OCI instance and run once to open all ports for all protocols at the host firewall layer, with the result persisted across reboots.

**Approach**

Use a small shell-based repo:

- `scripts/init-open-firewall.sh` performs the host initialization
- `README.md` documents usage and operational caveats
- `iptables-persistent` and `netfilter-persistent` are installed so the resulting IPv4 and IPv6 rules survive reboot

The script will:

1. Require root privileges
2. Install required packages non-interactively
3. Set `INPUT`, `FORWARD`, and `OUTPUT` default policies to `ACCEPT` for IPv4 and IPv6
4. Flush filter, nat, mangle, raw, and security tables when available
5. Write empty-allow rulesets to `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6`
6. Save and reload persistent firewall state
7. Print verification commands

**Trade-offs**

- This intentionally removes host-level filtering. That is correct for the requested bootstrap behavior, but it is not a secure default for general-purpose internet-facing workloads.
- Flushing all tables can disrupt existing Docker or custom firewall rules. This is acceptable because the stated use case is a new machine bootstrap.
- The repo targets Ubuntu/Debian only. Avoiding distro abstraction keeps the script simpler and less error-prone.

**Success Criteria**

- Running `sudo bash scripts/init-open-firewall.sh` on Ubuntu/Debian completes without prompts
- `sudo iptables -S` and `sudo ip6tables -S` show default `ACCEPT` policies
- `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6` exist and reflect the open-all state
- The repository is initialized locally and pushed to a public GitHub repository
