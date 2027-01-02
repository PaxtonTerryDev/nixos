{
  description = "Paxton's NixOS configuration";

  # Inputs: where things come from. Exact commits are pinned in flake.lock.
  inputs = {
    # The stable 26.11 branch, the same one your old channel tracked.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Home Manager. Its release branch must match your NixOS release.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      # Use our nixpkgs instead of downloading a second copy.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home Manager module for KDE Plasma settings (shortcuts, desktops, ...).
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  # Outputs: what this flake builds. Each input above arrives as an argument.
  outputs = { self, nixpkgs, home-manager, plasma-manager, ... }:
    let mkHost = name: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
            ./hosts/${name}/configuration.nix
            home-manager.nixosModules.home-manager
            {
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.backupFileExtension = "hm-backup";
                home-manager.sharedModules = [
                    plasma-manager.homeModules.plasma-manager
                ];
                home-manager.users.paxton = import ./home/home.nix;
            }
        ];
    };
    in {
        nixosConfigurations = {
            nixos-btw = mkHost "nixos-btw";
            work = mkHost "work";
	    laptop = mkHost "laptop";
        };

        # Per-project dev shell starters: `nix flake init -t /home/paxton/.config/nixos#<name>`
        templates = {
            rust = {
                path = ./templates/rust;
                description = "Rust dev shell pinned via rust-toolchain.toml, with matching rust-analyzer";
            };
            typescript = {
                path = ./templates/typescript;
                description = "TypeScript/Node dev shell with typescript-language-server";
            };
        };
    };
}
