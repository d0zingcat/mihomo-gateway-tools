# Hardening Guide

This document covers operational hardening for a `mihomo` LAN gateway managed
by this repository.

It focuses on reducing unnecessary exposure while keeping the gateway usable
for trusted LAN clients.

## Threat Model

The default toolkit automates operations. It does not assume the host is
already hardened.

Main risks on a gateway host:

- the controller API is reachable by too many clients
- the shared `secret` is weak or broadly distributed
- the host can write more files than needed
- the service runs with broader network exposure than intended
- automatic updates pull from remote sources without enough review
- SSH access is too broad for an internet-adjacent management host

## Highest-Priority Controls

If you only do a few things, do these first:

1. Restrict access to the controller port `9090`
2. Replace weak controller secrets
3. Limit inbound exposure to only the subnets that need the gateway
4. Review `/opt/clash` ownership and writable paths
5. Keep rollback paths working before relying on auto-update

## Controller API

### Problem

Many `mihomo` setups expose:

```yaml
external-controller: 0.0.0.0:9090
```

That makes the management API reachable from any interface on the host.

If the host is on a flat LAN, any machine on that LAN may be able to:

- inspect proxy groups
- switch active proxies
- reload config
- inspect traffic-related state

If the secret leaks, the controller becomes a remote administration API.

### Recommended options

#### Best: bind locally

If remote controller access is not needed:

```yaml
external-controller: 127.0.0.1:9090
```

Then access it via SSH port forwarding when needed:

```bash
ssh -L 9090:127.0.0.1:9090 ubuntu@YOUR_HOST
```

#### Acceptable: bind on LAN but firewall it

If LAN tools need direct access, keep the bind address but allow only trusted
client IPs or subnets with host firewall rules.

Examples:

- your admin laptop
- your home subnet
- a Tailscale subnet

Do not leave `9090` open to all interfaces without packet filtering.

### Secret hygiene

Avoid weak or memorable secrets.

Generate a new one:

```bash
openssl rand -base64 24
```

After changing the secret in config:

```bash
sudo mihomoctl test-config
sudo mihomoctl reload
```

## Firewalling

Use host firewalling to narrow inbound access.

Typical ports on this gateway:

- `7890` mixed proxy
- `53` DNS
- `9090` controller

Recommended policy:

- allow `7890` from trusted LAN subnets only
- allow `53` only from clients that should use this DNS
- allow `9090` only from admin IPs, or do not expose it at all
- deny these ports from untrusted interfaces

Example with `ufw`:

```bash
sudo ufw default deny incoming
sudo ufw allow from 192.168.10.0/24 to any port 7890 proto tcp
sudo ufw allow from 192.168.10.0/24 to any port 53
sudo ufw allow from 192.168.10.30 to any port 9090 proto tcp
sudo ufw enable
```

Adjust the source network and ports for your environment.

## SSH Access

Treat the host as an infrastructure box, not a casual desktop.

Recommended:

- disable password auth if keys are available
- disable root SSH login
- limit users who can SSH in
- restrict SSH exposure with firewall or VPN

Check current SSH posture:

```bash
sudo sshd -T | grep -E 'passwordauthentication|permitrootlogin|pubkeyauthentication'
```

## File Ownership and Writable Paths

`mihomo` needs a small set of writable runtime paths under `/opt/clash`, such
as:

- `profiles/`
- `ruleset/`
- `cache.db`
- `ASN.mmdb`

Everything else should be as static as practical.

Recommended review:

```bash
sudo ls -lah /opt/clash
sudo find /opt/clash -maxdepth 2 -ls | sed -n '1,120p'
```

The operational goal is:

- binaries are not broadly writable
- config backups are preserved
- runtime-generated files remain writable enough for the service to function

Do not casually grant `777` permissions to make provider refreshes work.

## Update Strategy

The toolkit supports automated:

- config refresh
- core update

Recommended posture:

- keep config auto-update enabled only if the source is fully trusted
- review `CHANGELOG.md` and release notes before adopting aggressive core update cadence
- ensure rollback works before relying on unattended updates

Before enabling automation on a new host:

```bash
sudo mihomoctl config update
sudo mihomoctl core update
sudo mihomoctl config rollback
sudo mihomoctl core versions
sudo mihomoctl doctor
```

## DNS Exposure

If `dns.listen` is set to `0.0.0.0:53`, the host is acting as a LAN DNS server.

That may be intended, but confirm:

- only trusted clients can reach it
- it is not exposed beyond the LAN
- upstream DNS and fallback strategy match your privacy and routing goals

If you do not need LAN-wide DNS, bind DNS more narrowly.

## Controller and Proxy Auditing

Periodic checks:

```bash
sudo mihomoctl doctor
sudo mihomoctl logs 100
sudo ss -lntup | grep -E ':53|:7890|:9090'
```

Review for:

- unexpected listening addresses
- failed provider refreshes
- controller access from unexpected clients
- direct traffic that should have matched a proxy group

## Recommended Baseline for This Repository

For a typical trusted home LAN setup, a reasonable baseline is:

- `external-controller` bound to `127.0.0.1:9090`
- strong random `secret`
- firewall rules for `7890` and `53`
- SSH key-only login
- `mihomoctl doctor` run after each deployment
- `core versions` and `config backups` reviewed before destructive changes

## What This Repository Does Not Yet Enforce

This toolkit documents and helps operate a host. It does not automatically:

- install firewall rules
- rotate secrets
- reconfigure SSH
- restrict controller bind addresses
- verify all provider sources cryptographically

Those should remain explicit operator choices.
