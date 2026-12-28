{ ... }:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Creates /dev/uinput with access for the uinput group.
  hardware.uinput.enable = true;
}
