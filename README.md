# Network Engineering Lab

A reference design for a small branch office: VLAN segmentation, inter-VLAN routing, firewall policy, SSH hardening, and operational runbooks.

> **Author:** Cole Scott

> **Scope:** This is a design and configuration lab, not a claim of a production deployment. Addresses use RFC 5737 documentation ranges where public IPs are shown.

## Scenario

A 60-person branch office needs:

- Separate user, voice, server, guest, and management networks
- A single egress point with NAT and stateful firewall policy
- Centralized DHCP and DNS for internal clients
- Secure, key-based SSH administration from a management VLAN
- Documented troubleshooting and change procedures

## Topology

```mermaid
flowchart TB
    Internet((Internet))
    ISP["ISP handoff<br/>203.0.113.1/30"]
    FW["Edge firewall<br/>outside 203.0.113.2/30<br/>inside 10.255.0.2/30"]
    CORE["CORE-SW01<br/>Layer 3 switch<br/>10.255.0.1/30"]
    ACC["ACC-SW01<br/>Layer 2 access switch"]
    SRV["Server VLAN 30<br/>10.20.30.0/24"]
    USERS["Users VLAN 10<br/>10.20.10.0/24"]
    VOICE["Voice VLAN 20<br/>10.20.20.0/24"]
    GUEST["Guest VLAN 40<br/>10.20.40.0/24"]
    MGMT["Management VLAN 99<br/>10.20.99.0/24"]

    Internet --- ISP --- FW --- CORE
    CORE --- SRV
    CORE --- ACC
    ACC --- USERS
    ACC --- VOICE
    ACC --- GUEST
    ACC --- MGMT
```

## Design at a glance

| Area | Decision |
|---|---|
| Core | Layer 3 switch performs inter-VLAN routing |
| Access | Layer 2 switch with 802.1Q trunk to core |
| Edge | Stateful firewall with NAT and default-deny policy |
| Native VLAN | 999, unused, to prevent VLAN hopping |
| DHCP | Centralized Windows Server in VLAN 30, relayed by core SVIs |
| DNS | Two internal servers in VLAN 30 |
| Guest | Internet-only; blocked from all RFC 1918 networks |
| Management | SSH from VLAN 99 / jump host only; no Telnet |
| SSH | Ed25519 keys, no passwords, host-key verification enabled |
| Routing | Static default route to firewall; summary route back to core |

## Documentation

| Document | Contents |
|---|---|
| [`docs/01-requirements.md`](docs/01-requirements.md) | Business and technical requirements |
| [`docs/02-ip-plan.md`](docs/02-ip-plan.md) | Subnets, gateways, DHCP ranges, DNS/NTP |
| [`docs/03-vlan-and-switching.md`](docs/03-vlan-and-switching.md) | VLANs, trunks, access ports, STP, port security |
| [`docs/04-routing.md`](docs/04-routing.md) | SVIs, transit link, static routes, verification |
| [`docs/05-firewall-policy.md`](docs/05-firewall-policy.md) | Rule matrix, NAT, logging, default deny |
| [`docs/06-ssh-hardening.md`](docs/06-ssh-hardening.md) | Keys, client config, sshd hardening, jump host |
| [`docs/07-troubleshooting-runbook.md`](docs/07-troubleshooting-runbook.md) | Layer-by-layer diagnosis and commands |
| [`docs/08-change-and-verification.md`](docs/08-change-and-verification.md) | Change template, rollback, validation |

## Configurations

| File | Purpose |
|---|---|
| [`configs/core-switch.cfg`](configs/core-switch.cfg) | VLANs, SVIs, DHCP relay, trunk, SSH ACL |
| [`configs/access-switch.cfg`](configs/access-switch.cfg) | Access ports, voice VLAN, guest, port security |
| [`configs/firewall-rules.csv`](configs/firewall-rules.csv) | Vendor-neutral policy matrix |
| [`configs/ssh_config.example`](configs/ssh_config.example) | Client aliases and jump host |
| [`configs/sshd_config.example`](configs/sshd_config.example) | Server-side hardening |
| [`configs/dhcp-scopes.ps1`](configs/dhcp-scopes.ps1) | Windows DHCP scope reference |

## Subnet calculator

The IP plan is backed by a small PowerShell tool that does the math instead of relying on a spreadsheet.

```powershell
./tools/Get-SubnetInfo.ps1 -Cidr 10.20.10.0/24
```

```
Cidr           : 10.20.10.0/24
Network        : 10.20.10.0
Broadcast      : 10.20.10.255
FirstHost      : 10.20.10.1
LastHost       : 10.20.10.254
UsableHosts    : 254
TotalAddresses : 256
SubnetMask     : 255.255.255.0
WildcardMask   : 0.0.0.255
PrefixLength   : 24
IsPrivate      : True
```

Run the checks:

```powershell
./tools/Test-SubnetInfo.ps1
```

```
PASS 10.20.10.0/24
PASS 10.255.0.0/30
PASS 10.20.10.42/32
PASS 0.0.0.0/0
PASS invalid CIDR rejected
All subnet tests passed.
```

## Validation checklist

- [ ] VLANs exist on core and access switches; trunk allows only required VLANs
- [ ] Native VLAN 999 is unused and carries no management traffic
- [ ] Each SVI responds to ping from its own subnet
- [ ] DHCP relay reaches 10.20.30.10 for VLANs 10, 20, and 40
- [ ] Clients receive the correct gateway, DNS, and lease
- [ ] Inter-VLAN policy matches the firewall matrix
- [ ] Guest VLAN cannot reach RFC 1918 space
- [ ] SSH works from the jump host and is denied elsewhere
- [ ] Password authentication and Telnet are disabled
- [ ] Configuration backups and rollback steps are recorded

## Skills demonstrated

- Subnetting and IP address management
- VLAN design and 802.1Q trunking
- Inter-VLAN routing and static routing
- DHCP relay and DNS configuration
- Stateful firewall policy and NAT
- SSH key management, jump hosts, and server hardening
- Operational documentation, troubleshooting, and change control

---

**Cole Scott**
