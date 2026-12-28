{ config, pkgs, ... }:

{
  programs.firefox.enable = true;
  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    git
    vim
    wget 
  ];
}
