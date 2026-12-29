{ ... }:

{
  # Define a user account. Don't forget to set a password with `passwd`.
  users.users."paxton" = {
    isNormalUser = true;
    description = "Paxton";
    # input: read keyboard events (voxtype's push-to-talk hotkey)
    # uinput: create a virtual keyboard (voxtype typing the text)
    extraGroups = [ "networkmanager" "wheel" "input" "uinput" "docker" ];
    # User packages and dotfiles live in home/home.nix (Home Manager).

    # SSH public keys allowed to log in as this user (password auth is
    # disabled - see networking.nix). Add one line per machine you want to
    # be able to ssh FROM, e.g. the key generated on your home machine so
    # it can ssh into "work", and vice versa.
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPU/dHWRwA0iIk0Es2Dkfal1VqX2yF8EmanXRfE4pz9F paxton@nixos-btw"
    ];
  };
}
