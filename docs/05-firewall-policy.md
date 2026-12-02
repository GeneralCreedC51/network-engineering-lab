# Firewall Policy

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Policy model

The firewall is stateful and default-deny. Only the flows below are permitted. Every deny is logged; allowed flows are logged where storage permits.

## Rule matrix

| # | Source | Destination | Service | Action | Log | Purpose |
|---:|---|---|---|---|---|---|
| 10 | VLAN 10 Users | Internet | TCP 80, 443 | Allow | Yes | Web access |
| 11 | VLAN 10 Users | VLAN 30 Servers | TCP 53, 88, 389, 445; UDP 53, 123 | Allow | Yes | DNS, auth, file, time |
| 12 | VLAN 10 Users | VLAN 20 Voice | Any | Deny | Yes | Keep user/voice separated |
| 20 | VLAN 20 Voice | VLAN 30 Servers | UDP 53, 123; TCP 80, 443 | Allow | Yes | Phone boot and management |
| 21 | VLAN 20 Voice | Internet | UDP 5060, 5061; RTP range | Allow | Yes | SIP and media |
| 30 | VLAN 30 Servers | Internet | TCP 443 | Allow | Yes | Vendor updates and APIs |
| 31 | VLAN 30 Servers | Internet | Any | Deny | Yes | Default server egress deny |
| 40 | VLAN 40 Guest | Internet | TCP 80, 443; UDP 53 | Allow | Yes | Guest web access |
| 41 | VLAN 40 Guest | RFC 1918 | Any | Deny | Yes | Guest isolation |
| 50 | VLAN 99 Mgmt | Infrastructure | TCP 22, 443 | Allow | Yes | Admin access from jump host |
| 51 | VLAN 99 Mgmt | Internet | Any | Deny | Yes | Management plane egress deny |
| 90 | Any | Any | Any | Deny | Yes | Explicit default deny |

## NAT

- Outbound NAT uses the public pool on the outside interface.
- No inbound NAT is configured unless a published service is approved.
- Guest traffic uses the same public pool but remains isolated by policy.
- NAT is not a security control; the rule matrix is.

## Address objects

| Object | Value |
|---|---|
| `NET_USERS` | 10.20.10.0/24 |
| `NET_VOICE` | 10.20.20.0/24 |
| `NET_SERVERS` | 10.20.30.0/24 |
| `NET_GUEST` | 10.20.40.0/24 |
| `NET_MGMT` | 10.20.99.0/24 |
| `NET_RFC1918` | 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 |
| `HOST_DNS01` | 10.20.30.10 |
| `HOST_DNS02` | 10.20.30.11 |
| `HOST_JUMP` | 10.20.99.10 |

## Verification

```text
show running-config | section access-list
show access-lists
show conn state
show log | include DENY
packet-tracer input inside tcp 10.20.40.50 49152 10.20.30.10 445
```

Expected results:

- Guest to server returns a deny with a logged reason.
- User to internet returns allow and is NAT translated.
- Management SSH from outside the jump host is denied.
- Default deny catches everything not explicitly listed.

## Change process

1. Add the rule to the matrix with an owner and business reason.
2. Review for least privilege and logging.
3. Apply during a maintenance window if the rule is broad.
4. Test the intended flow and at least one denied flow.
5. Record the rule, timestamp, and verification output.
6. Remove temporary rules at the end of the change window.

## Anti-patterns to avoid

- Allow any from the guest VLAN to RFC 1918
- Allow any from the server VLAN to the internet
- Disabling logging to reduce noise instead of tuning rules
- Using NAT as a substitute for policy
- Leaving temporary "allow any" rules in place
