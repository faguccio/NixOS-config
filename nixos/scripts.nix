{
  pkgs,
  config,
  ...
}: let
  sium = pkgs.writeShellScriptBin "rebuild-commit" ''
    set -e
    pushd "$HOME/mynix-conf"

    # Check config and dependency changes, including new files.
    if git diff --quiet -- '*.nix' flake.lock && git diff --cached --quiet -- '*.nix' flake.lock \
    && [ -z "$(git ls-files --others --exclude-standard -- '*.nix' flake.lock)" ]; then
        echo "No changes detected, exiting."
        popd
        exit 0
    fi


    alejandra . &>/dev/null \
        || ( alejandra . ; echo "formatting failed!" && exit 1)

    # Make new config files visible to Git-backed flakes without staging contents.
    git add --intent-to-add -- '*.nix' flake.lock

    # Shows your changes
    git diff -U0 -- '*.nix' flake.lock

    echo "NixOS Rebuilding..."

    # Keep the full build log and show its tail if rebuilding fails.

    sudo nixos-rebuild switch --flake .#Gesicht &>nixos-switch.log || { tail -n 80 nixos-switch.log; exit 1; }

    current=$(nixos-rebuild list-generations | awk '$NF == "True" {
        print "gen " $1 " (" $2 " " $3 ")"; exit
    }')
    [ -z "$current" ] && current="rebuild $(date -Iseconds)"

    # Commit all changes witih the generation metadata
    git add -A
    git commit -m "$current"
    git push

    # Back to where you were
    popd

    # Notify all OK!
    # notify-send -e "NixOS Rebuilt OK!" --icon=software-update-available
  '';

  run-thorium = pkgs.writeShellScriptBin "thorium" ''
    appimage-run ~/appimages/Thorium-2.4.1.AppImage
  '';

  bluetooth-connect = pkgs.writeShellScriptBin "bcon" ''
    echo 'connect 9C:49:52:19:3C:0B' | bluetoothctl
  '';
in {
  environment.systemPackages = [
    sium
    run-thorium
    bluetooth-connect
  ];
}
