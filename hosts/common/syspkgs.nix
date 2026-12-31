{ config, pkgs, ... }:

{
  programs.firefox.enable = true;
  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    kdePackages.krdc # RDP/VNC client, pairs with the krdpserver remote desktop server
    postgresql
  ];
}
