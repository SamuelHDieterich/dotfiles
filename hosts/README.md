# Hosts

The hostnames are named after famous scientists and inventors.

- [**tesla**](https://en.wikipedia.org/wiki/Nikola_Tesla): Personal laptop with NixOS (main device).
- [**turing**](https://en.wikipedia.org/wiki/Alan_Turing): Work laptop with Home-Manager (company device).
- **installer**: USB installer image with SSH and install tooling.
- [**lovelace**](https://en.wikipedia.org/wiki/Ada_Lovelace): Home server with NixOS (stable), ZFS on LUKS with TPM unlock.

## Secrets

Each machine decrypts with its SSH host key. `.sops.yaml` lists who can open each file, and whoever can open a file can also edit it.

The admin key needs only `sops edit <file>`. To edit with a machine's host key instead, inside `nix develop`:

```bash
sudo -v
SOPS_AGE_KEY_CMD='sudo ssh-to-age -private-key -i /etc/ssh/ssh_host_ed25519_key' sops edit <file>
```

## Adding a headless host

A headless host imports `ssh` and `sops`; its SSH host key is its sops identity. Generate the key once, here, so reinstalls keep it.

1. Hardware report and disk name, from the target's current OS:

   ```bash
   nixos-anywhere --flake .#<host> --target-host <target> --phases kexec \
     --no-use-machine-substituters \
     --generate-hardware-config nixos-facter hosts/<host>/facter.json
   ssh root@<ip> 'ls -l /dev/disk/by-path/ /dev/disk/by-id/'
   ```

   Name disks in disko by `by-path`: no serial in the repo, and only the install reads it.

2. Host key and its age recipient:

   ```bash
   tmp=$(mktemp -d)
   ssh-keygen -t ed25519 -N "" -C "root@<host>" -f "$tmp/key"
   ssh-to-age < "$tmp/key.pub"     # → age1…
   ```

3. In `.sops.yaml`, add the recipient as `&<host>`, a rule for `^hosts/<host>/secrets/secrets\.yaml$` with `*admin` and `*<host>` above the shared rule, and `*<host>` to the shared rule. Then:

   ```bash
   mkdir -p hosts/<host>/secrets
   sops encrypt --filename-override hosts/<host>/secrets/ssh_host_ed25519_key \
     --input-type binary --output-type binary "$tmp/key" > hosts/<host>/secrets/ssh_host_ed25519_key
   sops updatekeys secrets/secrets.yaml
   sops edit hosts/<host>/secrets/secrets.yaml
   git add --intent-to-add hosts/<host>/secrets hosts/<host>/facter.json
   ```

   Prove the host can decrypt before installing; a host that can't decrypt its user's password locks you out:

   ```bash
   for f in hosts/<host>/secrets/secrets.yaml secrets/secrets.yaml; do
     env -u SOPS_AGE_KEY_FILE HOME=/nonexistent XDG_CONFIG_HOME=/nonexistent \
       SOPS_AGE_KEY_CMD="ssh-to-age -private-key -i $tmp/key" \
       sops decrypt "$f" >/dev/null && echo "$f ok"
   done
   rm -r "$tmp"
   ```

4. Install, seeding the key through `--extra-files`:

   ```bash
   root=$(mktemp -d)
   install -d -m 755 "$root/etc/ssh"
   sops decrypt --input-type binary --output-type binary hosts/<host>/secrets/ssh_host_ed25519_key > "$root/etc/ssh/ssh_host_ed25519_key"
   chmod 600 "$root/etc/ssh/ssh_host_ed25519_key"
   nixos-anywhere --flake .#<host> --target-host <target> --extra-files "$root"
   rm -r "$root"
   ```

Hosts with an encrypted disk add `--disk-encryption-keys`; see the host's own README.

## Adding an installed machine

Import `sops` on the host, then follow steps 2 and 3 above on the machine. Leave out `facter.json`, and the host's own `secrets.yaml` if it has none. If no key there can open the shared secrets, push, run `sops updatekeys` where the admin key is, then pull.

Before the final `rm`, install the key. Switch only after it prints `installed`:

```bash
sudo test ! -e /etc/ssh/ssh_host_ed25519_key &&
  sudo install -D -m 600 "$tmp/key" /etc/ssh/ssh_host_ed25519_key &&
  echo installed
```

After a reinstall, don't create a new key: decrypt the stored one with the admin key, as in step 4, and install it the same way.
