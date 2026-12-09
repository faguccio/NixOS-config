# My NixOS Conf

Using sway, I'm a stud I know.


## Orca (StablyAI)

[Orca](https://github.com/stablyai/orca) is installed by `nixos/system-packages.nix`
using the pinned upstream AppImage in `nixos/packages/orca-stably.nix`. This is
not Nixpkgs' `orca` package (the GNOME screen reader).

Apply the configuration:

```sh
sudo nixos-rebuild switch
```

Then launch **Orca** from wofi, or run `orca-ide` (also available as `orca`).
Install and authenticate your preferred coding agent separately; this package
only installs Orca, not agent subscriptions or credentials.

To build and try it without rebuilding NixOS, run from this repository:

```sh
nix-build --no-out-link -E 'with import <nixpkgs> {}; callPackage ./nixos/packages/orca-stably.nix {}'
# Run <printed-store-path>/bin/orca-ide
```

The package currently supports x86_64 Linux. To upgrade, update `version` and
`hash` in `nixos/packages/orca-stably.nix`, then rebuild; do not use the in-app
updater to replace the read-only Nix store installation. Obtain the new hash with:

```sh
nix store prefetch-file --json 'https://github.com/stablyai/orca/releases/download/v<VERSION>/orca-linux.AppImage'
```

## Some Nix commands

- `nix-store --optimise`: hardlinks a bunch of stuff, saving memory
- `nix-collect-garbage --delete-older-than 1d`: delete all generations older than 1 day


## Upgrading Downgrding

- `nixos-rebuild switch --upgrade`
    - same as `nix-channel --update nixos; nixos-rebuild switch`

[More on upgrading](https://nixos.org/manual/nixos/stable/index.html#sec-upgrading)

## Not to forget 

You can install programs with `environment.systemPackages = with pkgs; [ sium ];` but whenever possible `programs.sium.enable = true` which will both install the program and provide some systemwide configuration.