# Change and Verification

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Change template

```text
Change ID:
Title:
Owner:
Date/time window:
Affected devices:
Affected services:
Risk level:
Approval:

Summary:

Pre-checks:
  1.
  2.

Implementation steps:
  1.
  2.

Verification:
  1.
  2.

Rollback:
  1.
  2.

Backup location:

Post-change notes:
```

## Pre-checks

- [ ] Backup running and startup configuration
- [ ] Record current routing and VLAN state
- [ ] Confirm out-of-band or console access
- [ ] Notify affected users
- [ ] Confirm rollback commands are written down
- [ ] Confirm the maintenance window is long enough

```text
copy running-config startup-config
copy running-config flash:backup-2026-12-02.cfg
show ip route
show vlan brief
show interfaces trunk
```

## Implementation rules

1. Make one logical change at a time.
2. Verify after each step; do not batch unverified changes.
3. Keep an SSH session open before changing management access.
4. Use `reload in 10` as a safety net for remote routing changes when appropriate.
5. Cancel the scheduled reload only after verification succeeds.

## Rollback

```text
configure replace flash:backup-2026-12-02.cfg force
```

or reverse the specific commands:

```text
no vlan 50
no interface Vlan50
no ip route 10.20.50.0 255.255.255.0 10.255.0.1
```

Rollback is not complete until the pre-change verification commands return the expected output.

## Post-checks

- [ ] VLAN exists on every required switch
- [ ] Trunk allows the new VLAN
- [ ] SVI is up/up and responds to ping
- [ ] DHCP relay and scope work
- [ ] Routing table contains the expected prefix
- [ ] Firewall policy allows only the intended flow
- [ ] Monitoring shows the new network
- [ ] Configuration backup is stored off-device
- [ ] Change record is closed with evidence

## Example: add VLAN 50 (CAMERAS)

| Step | Action | Verification |
|---:|---|---|
| 1 | Create VLAN 50 on core and access | `show vlan brief` |
| 2 | Add VLAN 50 to the trunk on both ends | `show interfaces trunk` |
| 3 | Create SVI 10.20.50.1/24 on core | `show ip interface brief` |
| 4 | Add `ip helper-address 10.20.30.10` | `show run interface vlan 50` |
| 5 | Create DHCP scope for 10.20.50.0/24 | `Get-DhcpServerv4Scope` |
| 6 | Add firewall rules for camera traffic | Policy hit counters |
| 7 | Assign camera ports to VLAN 50 | `show vlan brief` |
| 8 | Verify camera recording and remote view | Application test |
| 9 | Save configuration and back up | `show start` diff |

## Risk levels

| Level | Example | Approval |
|---|---|---|
| Low | Add an access port to an existing VLAN | Team lead |
| Medium | Add a VLAN or DHCP scope | Network manager |
| High | Change a trunk, route, or firewall policy | Change board |
| Emergency | Restore service during an outage | Incident commander, review after |

## Communication

- Announce start and finish in the operations channel.
- State impact in user terms: "wired users in Building A may reconnect."
- Escalate immediately if verification fails and rollback does not restore service.
- Publish a short post-change summary with evidence.
