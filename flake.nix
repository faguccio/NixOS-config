{
  description = "Fabio's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Preserve the existing Home Manager release during the flake migration.
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep OpenCode's existing pin and its upstream Nixpkgs dependency.
    opencode.url = "github:anomalyco/opencode/fe33a4c98e4a14214468a539be29f4b62311c67e";
  };

  outputs = inputs @ {
    nixpkgs,
    home-manager,
    ...
  }: {
    nixosConfigurations.Gesicht = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        home-manager.nixosModules.home-manager
        ./nixos/configuration.nix
      ];
    };
  };
}
