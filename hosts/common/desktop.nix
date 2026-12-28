{ ... }:

{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  security.polkit.enable = true;
  security.pam.services.swaylock = {};
}
