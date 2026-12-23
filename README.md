# yeldiR's nix config
## SOPS
I use sops to encrypt some data in git.
Not all hosts and users need this, but my primary user yeldir and my primary hosts do.

Each user and each host has its own age key.
So when adding a new host, it is necessary to put a list of age keys into /persist/sops/age/keys.txt or wherever configured, so that each required key is present.
For example to provision yeldir@recreate, which is my main host/user combo, the age keys for user-yeldir and for host-recreate are required.

## Setting up a new linux system
Follow the [quickstart guide](./QUICKSTART.md).

## Setting up a WSL system

I don't know if the hardware-configuration.nix changes depending on the host system. So far I assume that WSL is identical everywhere. YMMV.

The WSL setup does not use impermanence or sops, so no further setup and no encryption keys are required.

1. Prepare your system for WSL (install WSL latest version, enable optional features, whatever weird microsoft domain stuff your workstation requires)
2. Add a NixOS WSL instance according to [this guide](https://github.com/nix-community/NixOS-WSL) and start it
3. Clone this repo to ~/querbeet/workspace/nix-config, because it assumes that's where it's installed
4. Set your git username/email and gpg signing key in the [wsl home config](./home/nixos/wsl.nix)
5. Run `nixos-rebuild switch --flake ~/querbeet/workspace/nix-config#wsl --impure`
6. Restart WSL to be sure
7. Optional: If you want to use commit signing, import your private key

### User Systemd

If after starting the WSL VM your user's systemd bus does not work, which sometimes happens, you can start it by restarting your user unit:

```bash
sudo systemctl restart user@1000
```

## Assumed filesystem

Some parts of this config assume certain paths are present in the system,
because that is how I structure my systems. These paths are:

- ~/querbeet/nextcloud
- ~/querbeet/stuff/temp
- ~/querbeet/workspace/ledger
- ~/querbeet/workspace/nix-config
- ~/querbeet/workspace/obsidian
- ~/querbeet/workspace/private/qmk_firmware
- ~/querbeet/workspace/vendor
