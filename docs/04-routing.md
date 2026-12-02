# Routing

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Routing design

The core switch is the default gateway for every internal VLAN. The firewall is the only path to the internet.

```text
Users/Voice/Servers/Guest/Mgmt
              |
        Core SVIs (10.20.x.1)
              |
        Transit 10.255.0.0/30
              |
        Edge firewall
              |
        ISP 203.0.113.0/30
```

## Core switch

- `ip routing` is enabled.
- Each VLAN has an SVI and acts as the default gateway.
- A default route points to the firewall: `ip route 0.0.0.0 0.0.0.0 10.255.0.2`.
- No dynamic routing is required at this scale; static routing is simpler to audit.

## Edge firewall

- Default route points to the ISP: `0.0.0.0/0 -> 203.0.113.1`.
- A summary route points back to the core: `10.20.0.0/16 -> 10.255.0.1`.
- NAT translates internal addresses to the public pool on egress.
- The firewall blocks inbound traffic unless it matches an explicit published service.

## Why static routing here

| Factor | Static | Dynamic |
|---|---|---|
| One egress | Simple | Unnecessary overhead |
| Few subnets | Easy to audit | More moving parts |
| No redundant paths | No convergence benefit | No benefit |
| Change control | Explicit diff | Harder to review |

If the site grows to dual ISPs or multiple routers, move to OSPF or BGP with authenticated neighbors and documented route policy.

## Verification

```text
show ip route
show ip route 0.0.0.0
show ip interface brief
show ip arp
traceroute 8.8.8.8
ping 10.255.0.2
ping 10.20.30.10
```

Expected path from a user VLAN:

1. Default gateway: core SVI `10.20.10.1`
2. Transit: core `10.255.0.1` to firewall `10.255.0.2`
3. NAT: firewall public address
4. ISP: `203.0.113.1`
5. Internet

## Troubleshooting routing

| Symptom | Check |
|---|---|
| Can ping gateway but not internet | Default route on core, firewall inside interface, NAT |
| Can ping internet by IP but not name | DNS servers, DHCP option 006, firewall DNS policy |
| Some VLANs route, others do not | Missing SVI, `ip routing`, or VLAN not active |
| Asymmetric path | Multiple default routes or policy routing |
| Intermittent loss | Interface errors, duplex mismatch, QoS drop |

## Safety notes

- Do not advertise internal routes to the ISP.
- Do not enable proxy ARP as a workaround for a missing route.
- Keep the transit link point-to-point and documented.
- Test failover and rollback before changing the default route.
