# Troubleshooting Runbook

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## First questions

1. Who and what is affected? One user, one VLAN, one site, or everyone?
2. When did it start? What changed recently?
3. Is it wired, wireless, voice, or server-to-server?
4. Does it fail by name, by IP, or both?
5. Is the problem consistent or intermittent?

## Layer-by-layer approach

### Layer 1 — Physical

```text
show interfaces status
show interfaces counters errors
show interfaces transceiver
```

Check:

- Link state and speed/duplex
- CRC, input, and output errors
- Cable, patch panel, and SFP
- PoE budget for phones and access points

### Layer 2 — Switching

```text
show vlan brief
show interfaces trunk
show mac address-table
show spanning-tree vlan 10
show port-security interface GigabitEthernet1/0/5
show ip dhcp snooping binding
```

Check:

- Access port in the correct VLAN
- Trunk allows the VLAN and native VLAN matches
- MAC address learned on the expected port
- No err-disabled port or port-security violation
- No spanning-tree loop or root change

### Layer 3 — IP and routing

```text
show ip interface brief
show ip route
show ip arp
ping 10.20.10.1
traceroute 8.8.8.8
```

Check:

- Correct IP, mask, and gateway on the client
- SVI up/up
- ARP entry for the gateway
- Default route on the core
- Return route on the firewall

### Layer 4–7 — Services

```text
nslookup server.branch.example.internal 10.20.30.10
Test-NetConnection server.branch.example.internal -Port 445
curl -v https://example.com
```

Check:

- DNS resolution and correct server
- TCP handshake to the service port
- TLS certificate validity
- Application logs and authentication

## Common tickets

### No DHCP address

| Check | Command |
|---|---|
| Port VLAN | `show vlan brief` |
| SVI relay | `show run interface vlan 10` |
| DHCP scope and lease | `Get-DhcpServerv4Scope`, `Get-DhcpServerv4Lease` |
| DHCP snooping | `show ip dhcp snooping binding` |
| VLAN allowed on trunk | `show interfaces trunk` |

Common causes: wrong access VLAN, missing `ip helper-address`, exhausted scope, untrusted DHCP port, or a rogue DHCP server.

### Can ping by IP but not by name

- Verify DHCP option 006 or static DNS.
- Query the internal DNS server directly.
- Check firewall policy from the client VLAN to UDP/TCP 53.
- Check forwarders and conditional forwarders on the DNS server.

### No internet access

1. Ping the default gateway.
2. Ping the firewall inside interface.
3. Check the firewall NAT and policy hit counters.
4. Check the default route on the core and firewall.
5. Test a public IP by address, then by name.

### One-way voice audio

- Confirm the phone is in VLAN 20 and has the correct TFTP option.
- Check RTP ports in the firewall policy.
- Check QoS markings and trust boundaries.
- Check for asymmetric routing.
- Capture on both sides if needed.

### Guest cannot reach the internet

- Confirm guest VLAN and DHCP scope.
- Check the guest-to-internet allow rule.
- Verify DNS is permitted.
- Confirm the guest-to-RFC1918 deny rule is above any broad allow.

### SSH fails

| Symptom | Check |
|---|---|
| Connection timed out | Firewall rule, management ACL, routing |
| Permission denied (publickey) | Key installed, username, file permissions |
| Host key changed | Verify fingerprint before trusting |
| Works from jump host only | Expected; management ACL is working |
| Password prompt appears | Password auth is still enabled somewhere |

## Evidence to collect

- Exact timestamp and timezone
- Source and destination IP, port, and protocol
- Device hostname and interface
- Relevant `show` command output
- Firewall policy hit and log entry
- Packet capture if the issue is intermittent

## Escalation

| Tier | Scope | Handoff |
|---|---|---|
| 1 | Single user, cabling, DHCP lease | Ticket with client IP and port |
| 2 | VLAN, routing, firewall policy | Config diff and packet capture |
| 3 | ISP, hardware failure, design change | Vendor case and change record |

## Post-incident

- Record the root cause, not just the fix.
- Add a monitoring check if the issue was silent.
- Update the runbook if a command or assumption was wrong.
- Link the incident to the change that caused or resolved it.
