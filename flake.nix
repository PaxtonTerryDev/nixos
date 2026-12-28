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
  outputs = { self, nixpkgs, home-manager, plasma-manager, ... }: {
    # One entry per machine. The name matches your hostname, so
    # `nixos-rebuild --flake ~/.config/nixos` picks this one automatically.
    nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/nixos-btw/configuration.nix

        # Run Home Manager as part of nixos-rebuild.
        home-manager.nixosModules.home-manager
        {
          # Use the system's nixpkgs (and its allowUnfree setting).
          home-manager.useGlobalPkgs = true;
          # Install user packages into the user's profile via NixOS.
          home-manager.useUserPackages = true;
          # If a file Home Manager wants to manage already exists,
          # rename it to <name>.hm-backup instead of failing.
          home-manager.backupFileExtension = "hm-backup";
          # Extra modules available to every Home Manager user.
          home-manager.sharedModules = [
            plasma-manager.homeModules.plasma-manager
          ];

          home-manager.users.paxton = import ./home/home.nix;
        }
      ];
    };
  };
}
