# Shared NixOS configuration, split by concept. Imported by each host's
# configuration.nix as ../common.
{ ... }:

{
  imports = [
    ./boot.nix
    ./networking.nix
    ./locale.nix
    ./desktop.nix
    ./fonts.nix
    ./audio.nix
    ./hardware.nix
    ./programs.nix
    ./users.nix
    ./oscfg.nix
    ./syspkgs.nix
    ./tailscale.nix
    ./virtualisation.nix
  ];
}
