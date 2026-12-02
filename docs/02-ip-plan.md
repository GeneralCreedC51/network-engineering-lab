# IP Plan

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Summary

The branch uses `10.20.0.0/16` internally. Each function gets a `/24`, which leaves room for growth without renumbering.

| VLAN | Name | Subnet | Gateway | DHCP range | Notes |
|---:|---|---|---|---|---|
| 10 | USERS | 10.20.10.0/24 | 10.20.10.1 | 10.20.10.100–200 | Laptops, desktops, printers |
| 20 | VOICE | 10.20.20.0/24 | 10.20.20.1 | 10.20.20.100–150 | IP phones; option 150 for TFTP |
| 30 | SERVERS | 10.20.30.0/24 | 10.20.30.1 | None | Static server addresses |
| 40 | GUEST | 10.20.40.0/24 | 10.20.40.1 | 10.20.40.100–200 | Internet only |
| 99 | MGMT | 10.20.99.0/24 | 10.20.99.1 | None | Infrastructure management |
| 999 | BLACKHOLE | Unused | None | None | Native VLAN only |
| — | TRANSIT | 10.255.0.0/30 | Core 10.255.0.1 | None | Core-to-firewall link |

## Static assignments

| Address | Device | Purpose |
|---|---|---|
| 10.20.10.20–29 | Printers | Reserved static range |
| 10.20.20.10 | Voice gateway / SIP SBC | Telephony services |
| 10.20.30.10 | DC01 | DNS, DHCP, NTP |
| 10.20.30.11 | DC02 | DNS, NTP |
| 10.20.30.20 | File server | Department shares |
| 10.20.30.30 | Monitoring | SNMP polling and syslog |
| 10.20.99.10 | Jump host | SSH administration |
| 10.20.99.11 | CORE-SW01 | Management SVI |
| 10.20.99.12 | ACC-SW01 | Management SVI |
| 10.20.99.13 | Edge firewall | Management |
| 10.255.0.1 | CORE-SW01 | Transit to firewall |
| 10.255.0.2 | Edge firewall | Transit to core |

## DHCP options

| Option | Value | Applies to |
|---|---|---|
| 003 Router | VLAN gateway | All scopes |
| 006 DNS Servers | 10.20.30.10, 10.20.30.11 | All scopes |
| 015 Domain Name | `branch.example.internal` | All scopes |
| 042 NTP Servers | 10.20.30.10, 10.20.30.11 | All scopes |
| 150 TFTP Server | 10.20.20.10 | Voice scope |
| Lease duration | 8 hours | Users and voice |
| Lease duration | 2 hours | Guest |

## Subnet math checks

| Subnet | Network | First host | Last host | Broadcast | Usable |
|---|---|---|---|---|---|
| 10.20.10.0/24 | 10.20.10.0 | 10.20.10.1 | 10.20.10.254 | 10.20.10.255 | 254 |
| 10.20.20.0/24 | 10.20.20.0 | 10.20.20.1 | 10.20.20.254 | 10.20.20.255 | 254 |
| 10.20.30.0/24 | 10.20.30.0 | 10.20.30.1 | 10.20.30.254 | 10.20.30.255 | 254 |
| 10.20.40.0/24 | 10.20.40.0 | 10.20.40.1 | 10.20.40.254 | 10.20.40.255 | 254 |
| 10.20.99.0/24 | 10.20.99.0 | 10.20.99.1 | 10.20.99.254 | 10.20.99.255 | 254 |
| 10.255.0.0/30 | 10.255.0.0 | 10.255.0.1 | 10.255.0.2 | 10.255.0.3 | 2 |

## Design notes

- `.1` is always the gateway for a VLAN, which keeps troubleshooting predictable.
- DHCP ranges start at `.100` so static infrastructure never collides with leases.
- Guest devices receive a short lease to reduce address pressure.
- The transit link is a `/30`; point-to-point links do not need a full subnet.
- Public addresses are from TEST-NET ranges for documentation only.
