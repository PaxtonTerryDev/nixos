{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../common
  ];
  networking.hostName = "work";

  environment.systemPackages = with pkgs; [
    dbeaver-bin
  ];
}
