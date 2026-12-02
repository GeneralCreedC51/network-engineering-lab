# VLANs and Switching

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## VLAN plan

| VLAN | Name | Purpose | Ports |
|---:|---|---|---|
| 10 | USERS | User data | Access ports 1–10 |
| 20 | VOICE | IP phones | Voice VLAN on ports 11–16 |
| 30 | SERVERS | Server farm | Access ports 17–20 |
| 40 | GUEST | Guest Wi-Fi | Access/trunk port 21–22 |
| 99 | MGMT | Infrastructure management | Access port 24 |
| 999 | BLACKHOLE | Unused native VLAN | Trunk native only |

## Trunk design

- The core-to-access link is an 802.1Q trunk.
- Only VLANs 10, 20, 30, 40, and 99 are allowed.
- VLAN 999 is the native VLAN and has no hosts or SVI.
- DTP negotiation is disabled with `switchport nonegotiate`.
- The trunk is explicitly configured on both ends; neither side auto-negotiates.

## Access port rules

1. Every port is explicitly set to access or trunk mode. No dynamic ports.
2. Unused ports are shut down and placed in VLAN 999.
3. `PortFast` and BPDU Guard are enabled on end-device ports.
4. Port security limits MAC counts; sticky addresses are used only where appropriate.
5. Voice ports trust CoS from the phone and place the phone in VLAN 20.
6. Server ports allow multiple MACs because virtualization may present several.

## Spanning tree

- Rapid PVST+ is enabled.
- The core switch is the primary root for all VLANs.
- The access switch is the secondary root.
- `PortFast` and `BPDU Guard` protect the access edge.
- Root Guard is applied to ports facing downstream switches.

## Verification commands

```text
show vlan brief
show interfaces trunk
show interfaces status
show spanning-tree summary
show spanning-tree vlan 10
show mac address-table
show port-security interface GigabitEthernet1/0/5
show ip dhcp snooping binding
```

## Common failure modes

| Symptom | Likely cause | Check |
|---|---|---|
| Clients get no DHCP | Access port in wrong VLAN, relay missing | `show vlan brief`, SVI `ip helper-address` |
| Trunk up but VLAN missing | VLAN not allowed on trunk | `show interfaces trunk` |
| Intermittent connectivity | Native VLAN mismatch | `show interfaces trunk` |
| Port goes err-disabled | Port security violation | `show port-security`, `show interfaces status err-disabled` |
| Guest can reach internal hosts | ACL missing or wrong VLAN | Firewall policy and VLAN assignment |
| Broadcast storm | Loop, BPDU Guard not enabled | `show spanning-tree`, port states |

## Change discipline

- Create the VLAN on every switch before assigning ports.
- Change one trunk at a time and verify allowed VLANs after each change.
- Never use VLAN 1 for user traffic.
- Document port assignments in the IP plan or a DCIM system.
