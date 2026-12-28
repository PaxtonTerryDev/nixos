{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    font-awesome
    jetbrains-mono
  ];

  # Make JetBrains Mono the default monospace font system-wide.
  fonts.fontconfig.defaultFonts.monospace = [ "JetBrains Mono" ];
}
