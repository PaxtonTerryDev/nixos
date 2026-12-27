{
  description = "Paxton's NixOS configuration";

  # Inputs: where things come from. Exact commits are pinned in flake.lock.
  inputs = {
    # The stable 26.11 branch, the same one your old channel tracked.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  # Outputs: what this flake builds. Each input above arrives as an argument.
  outputs = { self, nixpkgs, ... }: {
    # One entry per machine. The name matches your hostname, so
    # `nixos-rebuild --flake ~/nixos-config` picks this one automatically.
    nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/nixos-btw/configuration.nix
      ];
    };
  };
}
