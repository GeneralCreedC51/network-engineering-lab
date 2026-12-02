# Requirements

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Business requirements

| ID | Requirement |
|---|---|
| BR-1 | Support 60 users, 30 IP phones, 10 servers, and guest Wi-Fi |
| BR-2 | Keep guest traffic isolated from internal systems |
| BR-3 | Provide resilient internal DNS and centralized DHCP |
| BR-4 | Allow administrators to manage devices remotely without passwords |
| BR-5 | Support a single internet egress with NAT |
| BR-6 | Document changes and provide a rollback path |

## Technical requirements

| ID | Requirement | Design response |
|---|---|---|
| TR-1 | Segment users, voice, servers, guests, and management | VLANs 10, 20, 30, 40, 99 |
| TR-2 | Route between VLANs | Layer 3 SVIs on the core switch |
| TR-3 | Prevent VLAN hopping | Dedicated unused native VLAN 999; DTP disabled |
| TR-4 | Centralize address assignment | Windows DHCP in VLAN 30; `ip helper-address` on SVIs |
| TR-5 | Provide internal name resolution | Two DNS servers in VLAN 30 |
| TR-6 | Enforce least-privilege access | Default-deny firewall policy; guest isolation |
| TR-7 | Secure management plane | SSHv2 only; management ACL; jump host |
| TR-8 | Preserve voice quality | Voice VLAN 20; QoS trust boundary at access ports |
| TR-9 | Keep time consistent | Internal NTP servers in VLAN 30 |
| TR-10 | Recover from failed changes | Startup-config backup and documented rollback |

## Assumptions

- The ISP provides a /30 handoff and a small public NAT pool.
- The core switch supports Layer 3 SVIs and DHCP relay.
- The access switch supports 802.1Q, Rapid PVST+, port security, and DHCP snooping.
- A Windows Server hosts DHCP and DNS roles.
- Administrators connect through a management jump host on VLAN 99.
- Public addresses shown are documentation ranges, not real allocations.

## Out of scope

- Dual-ISP failover and BGP
- Site-to-site VPN
- Wireless controller configuration
- Identity provider integration
- Full disaster recovery

These are listed as next steps rather than implied capabilities.
