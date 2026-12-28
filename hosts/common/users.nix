{ ... }:

{
  # Define a user account. Don't forget to set a password with `passwd`.
  users.users."paxton" = {
    isNormalUser = true;
    description = "Paxton";
    # input: read keyboard events (voxtype's push-to-talk hotkey)
    # uinput: create a virtual keyboard (voxtype typing the text)
    extraGroups = [ "networkmanager" "wheel" "input" "uinput" ];
    # User packages and dotfiles live in home/home.nix (Home Manager).
  };
}
