# SSH Hardening

> Part of the [Network Engineering Lab](../README.md) by **Cole Scott**

## Goals

- No password authentication
- No direct root login
- Management access only from the management VLAN or jump host
- Host key verification enabled
- Small, auditable key set with a rotation process

## Key workflow

```bash
# Create a dedicated key for network administration
ssh-keygen -t ed25519 -a 100 -C "cole.scott@network-admin" -f ~/.ssh/id_ed25519_netadmin

# Copy the public key to a device
ssh-copy-id -i ~/.ssh/id_ed25519_netadmin.pub netadmin@10.0.0.1

# Or install it manually
cat ~/.ssh/id_ed25519_netadmin.pub
```

On the device:

```text
ip ssh pubkey-chain
  username netadmin
    key-hash ssh-rsa SHA256:...
```

For Linux-based appliances, append the public key to `~/.ssh/authorized_keys` with mode `600` and directory mode `700`.

## Client configuration

See [`configs/ssh_config.example`](../configs/ssh_config.example).

```sshconfig
Host core-switch
    HostName 10.20.99.11
    User netadmin
    IdentityFile ~/.ssh/id_ed25519_netadmin
    IdentitiesOnly yes
    ServerAliveInterval 30
    ServerAliveCountMax 3

Host acc-switch
    HostName 10.20.99.12
    User netadmin
    IdentityFile ~/.ssh/id_ed25519_netadmin
    IdentitiesOnly yes

Host branch-*
    User netadmin
    IdentityFile ~/.ssh/id_ed25519_netadmin
    IdentitiesOnly yes
    ProxyJump jump-host
```

Connect with the alias:

```bash
ssh core-switch
```

## Jump host

```text
Admin workstation (VLAN 99) -> jump-host 10.20.99.10 -> devices
```

- The jump host is the only source allowed to reach TCP/22 on infrastructure.
- The jump host logs sessions and is patched like a server.
- Use `ProxyJump` instead of copying keys to every workstation.
- Do not enable agent forwarding to untrusted hosts.

## Server hardening

See [`configs/sshd_config.example`](../configs/sshd_config.example).

Key settings:

```text
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
X11Forwarding no
AllowTcpForwarding no
AllowAgentForwarding no
Banner /etc/ssh/banner
AllowUsers netadmin
```

Validate and reload carefully:

```bash
sudo sshd -t
sudo systemctl reload ssh
```

Keep an existing session open until a second session proves the new configuration works.

## Management ACL

On Cisco-style devices:

```text
ip access-list standard MGMT-SSH
 permit 10.20.99.0 0.0.0.255
 deny any log

line vty 0 15
 transport input ssh
 access-class MGMT-SSH in
 login local
```

The ACL is a second layer. The firewall rule is the first.

## Verification

```bash
ssh -vv core-switch
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no netadmin@10.20.99.11
ssh-keyscan -t ed25519 10.20.99.11
```

Expected:

- Key authentication succeeds.
- Password authentication is refused.
- The host key fingerprint matches the documented value.
- SSH from a user VLAN is blocked by the firewall and the device ACL.

## Rotation and revocation

1. Generate a new key with a new comment.
2. Install the new public key.
3. Test a new session.
4. Remove the old key.
5. Update the key inventory with owner and expiry.
6. Review keys quarterly and after role changes.

## Common mistakes

- Copying private keys to shared jump hosts
- Setting `StrictHostKeyChecking no` to silence warnings
- Allowing password auth "temporarily"
- Reusing one key for every administrator
- Forgetting to restrict SSH at the firewall
- Reloading sshd without a second session open
