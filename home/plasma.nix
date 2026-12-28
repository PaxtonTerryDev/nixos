# KDE Plasma settings, via plasma-manager.
# Options: https://nix-community.github.io/plasma-manager/options.xhtml
#
# plasma-manager only writes the keys listed here. Anything else you change
# in System Settings stays as you set it. Log out and back in after a
# rebuild for shortcut changes to take effect.
{ lib, ... }:

let
  desktops = 5;

  # Builds { "Switch to Desktop 1" = "Meta+1"; ... } for desktops 1..N.
  # lib.genList f n calls f with 0 .. n-1.
  perDesktop = f: lib.listToAttrs (lib.genList (i: f (i + 1)) desktops);

  # KDE sometimes records Meta+Shift+<digit> as the shifted symbol instead,
  # so bind both spellings.
  shiftedDigit = [ "!" "@" "#" "$" "%" "^" "&" "*" "(" ];
in
{
  programs.plasma = {
    enable = true;

    # Workspaces: KDE calls them virtual desktops. Note that switching
    # changes every monitor at once (unlike per-monitor workspaces in
    # Hyprland/Omarchy).
    kwin.virtualDesktops = {
      number = desktops;
      rows = 1;
    };

    shortcuts = {
      kwin =
        # Super+N: go to desktop N
        perDesktop (n: lib.nameValuePair "Switch to Desktop ${toString n}" "Meta+${toString n}")
        # Super+Shift+N: send the focused window to desktop N
        // perDesktop (n: lib.nameValuePair "Window to Desktop ${toString n}" [
          "Meta+Shift+${toString n}"
          "Meta+${builtins.elemAt shiftedDigit (n - 1)}"
        ]);

      # Plasma binds Super+1..9 to "open the Nth app in the taskbar" by
      # default. Unbind those so they don't fight the desktop shortcuts.
      plasmashell = lib.listToAttrs (lib.genList
        (i: lib.nameValuePair "activate task manager entry ${toString (i + 1)}" [ ])
        9);
    };

    # Custom command shortcuts.
    hotkeys.commands = {
      launch-terminal = {
        name = "Launch Ghostty";
        key = "Meta+Return";
        command = "ghostty";
      };
    };

    # Default terminal for Dolphin's "Open Terminal Here", KRunner, etc.
    configFile.kdeglobals.General = {
      TerminalApplication = "ghostty";
      TerminalService = "com.mitchellh.ghostty.desktop";
    };
  };
}
