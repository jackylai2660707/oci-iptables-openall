# OCI Iptables Open-All Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a small public repo containing a repeatable Ubuntu/Debian bootstrap script that opens all IPv4 and IPv6 firewall traffic and persists that state across reboot.

**Architecture:** Keep the project as a single shell entrypoint plus documentation. The script installs `iptables-persistent`, rewrites host firewall state to permissive defaults for both IPv4 and IPv6, persists the rules, and prints verification steps.

**Tech Stack:** Bash, `iptables`, `ip6tables`, `iptables-persistent`, `netfilter-persistent`, Git, GitHub CLI

---

### Task 1: Scaffold the repository

**Files:**
- Create: `README.md`
- Create: `.gitignore`
- Create: `scripts/init-open-firewall.sh`

- [ ] **Step 1: Create the repository skeleton**

Add a README, a root `.gitignore`, and a scripts directory with one executable shell script.

- [ ] **Step 2: Verify shell syntax guardrails**

Run: `bash -n scripts/init-open-firewall.sh`
Expected: no output and exit code `0`

- [ ] **Step 3: Commit the scaffold**

Run:

```bash
git add README.md .gitignore scripts/init-open-firewall.sh
git commit -m "feat: add OCI iptables open-all bootstrap script"
```

### Task 2: Implement the firewall initialization flow

**Files:**
- Modify: `scripts/init-open-firewall.sh`
- Modify: `README.md`

- [ ] **Step 1: Add environment and privilege checks**

Require root, confirm `apt-get` exists, and export `DEBIAN_FRONTEND=noninteractive`.

- [ ] **Step 2: Add package installation**

Install `iptables`, `iptables-persistent`, and `netfilter-persistent` non-interactively, pre-seeding autosave for IPv4 and IPv6.

- [ ] **Step 3: Add IPv4/IPv6 rule reset**

For both `iptables` and `ip6tables`, set `INPUT`, `FORWARD`, and `OUTPUT` policies to `ACCEPT`, flush built-in and custom chains, and clear optional tables when present.

- [ ] **Step 4: Add persistence and verification output**

Write rules to `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6`, run `netfilter-persistent save` and `netfilter-persistent reload`, then print verification commands.

- [ ] **Step 5: Re-run syntax verification**

Run: `bash -n scripts/init-open-firewall.sh`
Expected: no output and exit code `0`

- [ ] **Step 6: Commit the implementation**

Run:

```bash
git add README.md scripts/init-open-firewall.sh
git commit -m "feat: persist permissive iptables rules on Debian hosts"
```

### Task 3: Publish the repository

**Files:**
- Modify: `.git/config`

- [ ] **Step 1: Initialize git**

Run: `git init`
Expected: repository initialized on the current branch

- [ ] **Step 2: Create the first commit**

Run: `git add . && git commit -m "feat: add OCI iptables open-all bootstrap repo"`
Expected: working tree becomes clean

- [ ] **Step 3: Create and push the public GitHub repository**

Run:

```bash
gh repo create oci-iptables-openall --public --source=. --remote=origin --push
```

Expected: the repository is created under the authenticated GitHub account and the local branch is pushed
