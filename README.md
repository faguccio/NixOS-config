# My NixOS Conf

Using sway, I'm a stud I know.


## Some Nix commands

- `nix-store --optimise`: hardlinks a bunch of stuff, saving memory
- `nix-collect-garbage --delete-older-than 1d`: delete all generations older than 1 day


## Building and switching

Run these commands from the repository root (`~/mynix-conf`). The flake defines
this machine as `Gesicht` and imports the existing modules under `nixos/`.

```sh
# New files must be known to Git for the flake to include them.
git add flake.nix flake.lock
# Also git add any new modules before building.

# Evaluate the configuration without building or activating it.
nix flake check --no-build

# Build without changing the running system.
nixos-rebuild build --flake .#Gesicht

# Activate the configuration.
sudo nixos-rebuild switch --flake .#Gesicht
```

After the first switch, `rebuild-commit` uses this flake from the repository root,
notices lockfile changes, and makes new Nix files visible to the flake. As before,
it switches the system, commits all repository changes, and pushes on success.
Review your changes before running it.

## Updating and rolling back

`flake.lock` pins Nixpkgs, unstable packages, Home Manager, and OpenCode. Commit it
alongside your configuration. Channel updates and `--upgrade` are no longer part
of this configuration's update workflow.

```sh
# Update all branch-based inputs, or just one input.
nix flake update
# Alternatively:
nix flake update nixpkgs-unstable

# Review the dependency changes, build, then activate when ready.
git diff -- flake.lock
nixos-rebuild build --flake .#Gesicht
sudo nixos-rebuild switch --flake .#Gesicht
```

## Not to forget

You can install programs with `environment.systemPackages = with pkgs; [ sium ];` but whenever possible `programs.sium.enable = true` which will both install the program and provide some systemwide configuration.
