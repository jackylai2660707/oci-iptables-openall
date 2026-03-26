#!/usr/bin/env bash

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "This script must be run as root. Use: sudo bash scripts/init-open-firewall.sh" >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script supports Ubuntu/Debian hosts with apt-get." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

preseed_iptables_persistent() {
  if command -v debconf-set-selections >/dev/null 2>&1; then
    debconf-set-selections <<'EOF'
iptables-persistent iptables-persistent/autosave_v4 boolean true
iptables-persistent iptables-persistent/autosave_v6 boolean true
EOF
  fi
}

install_packages() {
  apt-get update
  preseed_iptables_persistent
  apt-get install -y iptables iptables-persistent netfilter-persistent
}

flush_table_if_present() {
  local bin="$1"
  local table="$2"

  if "${bin}" -t "${table}" -S >/dev/null 2>&1; then
    "${bin}" -t "${table}" -F
    "${bin}" -t "${table}" -X
  fi
}

reset_ruleset() {
  local bin="$1"

  "${bin}" -P INPUT ACCEPT
  "${bin}" -P FORWARD ACCEPT
  "${bin}" -P OUTPUT ACCEPT
  "${bin}" -F
  "${bin}" -X
  flush_table_if_present "${bin}" nat
  flush_table_if_present "${bin}" mangle
  flush_table_if_present "${bin}" raw
  flush_table_if_present "${bin}" security
}

persist_rules() {
  install -d -m 0755 /etc/iptables
  iptables-save > /etc/iptables/rules.v4
  ip6tables-save > /etc/iptables/rules.v6

  if command -v systemctl >/dev/null 2>&1; then
    systemctl enable netfilter-persistent >/dev/null 2>&1 || true
  fi

  netfilter-persistent save
  netfilter-persistent reload
}

print_summary() {
  cat <<'EOF'
Firewall reset complete.

Verification commands:
  sudo iptables -S
  sudo ip6tables -S
  sudo cat /etc/iptables/rules.v4
  sudo cat /etc/iptables/rules.v6
EOF
}

install_packages
reset_ruleset iptables
reset_ruleset ip6tables
persist_rules
print_summary
