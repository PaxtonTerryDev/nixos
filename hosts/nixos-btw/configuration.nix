{
  imports = [
    ./hardware-configuration.nix
    ../common
    ./steam.nix
  ];
  networking.hostName = "nixos-btw";
}
