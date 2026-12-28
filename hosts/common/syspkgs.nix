{ config, pkgs, ... }:

{
  programs.firefox.enable = true;
  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    fuzzel             # app launcher
    waybar             # top bar
    mako               # notifications
    swaylock           # screen lock
    swaybg             # wallpaper
    xwayland-satellite # older X11 apps
    brightnessctl      # brightness keys
  ];
}
