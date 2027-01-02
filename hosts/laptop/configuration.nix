{
  imports = [
    ./hardware-configuration.nix
    ../common
    ./steam.nix
  ];
  networking.hostName = "laptop";
}
