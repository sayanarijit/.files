# My Dotfiles

## Setup a new laptop

The flake declares the `katana` and `kunai` hosts in `nixos/modules/hosts/hosts.nix`. Choose the host that matches the laptop's hardware; do not use an existing host configuration when the hardware and host-specific services differ.

### 1. Install NixOS

Install NixOS normally and generate `/etc/nixos/hardware-configuration.nix`. Enable flakes for the installation shell:

```bash
nix --extra-experimental-features 'nix-command flakes' flake --help
```

### 2. Clone this repository and decrypt secrets

```bash
cd
git clone git@github.com:sayanarijit/.files.git ~/.files
nix run nixpkgs#uv run ctg decrypt
```

The NixOS flake is in `nixos/`.

### 3. Select an existing host

For example, to build the laptop configuration declared as `katana`:

```bash
nix flake show ~/.files/nixos --impure
```

The host configuration is applied with `nixosConfigurations.katana`. Review `nixos/katana/configuration.nix` before rebuilding because it contains laptop-specific settings, including the NVIDIA and Intel GPU bus IDs. Replace `katana` with `kunai` only when installing the host configuration declared for that machine.

### 4. Validate and build

Impure evaluation is required because the host modules import `/etc/nixos/hardware-configuration.nix`.

```bash
cd ~/.files
nix flake check ./nixos --impure
sudo nixos-rebuild switch --flake ~/.files/nixos#katana --impure --sudo
```

To build another declared host, substitute its name in the final command, for example:

```bash
sudo nixos-rebuild switch --flake ~/.files/nixos#kunai --impure --sudo
```

Later, update the current host with:

```bash
sudo nixos-rebuild switch --flake ~/.files/nixos#$(hostname) --impure --sudo
```

### 5. Verify

```bash
nix flake metadata ~/.files/nixos
nixos-rebuild list-generations
systemctl --failed
```

## Sync dotfiles

```bash
dotsync
```

Or:

```bash
cd ~/.files && make sync
```

## Manual

OS & Desktop: KDE Plasma + KWin + krohnkite

Keyboard: Delay: 200ms, Repeat: 50 r/s
