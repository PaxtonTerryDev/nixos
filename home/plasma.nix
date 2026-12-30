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

    # Mirrors the manually-set values already live on nixos-btw
    # (~/.config/kscreenlockerrc, ~/.config/powerdevilrc): never auto-lock
    # and never auto-suspend on AC. Shared across hosts, so this also fixes
    # `work` going to sleep and dropping off the tailnet while unattended.
    kscreenlocker = {
      autoLock = false;
      timeout = 0;
    };
    powerdevil.AC.autoSuspend.action = "nothing";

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
        9)
        # Super+Enter: focus the first pinned taskbar app, or launch it if
        # it isn't running. Pin Zellij as the FIRST taskbar entry for this
        # to act as "focus or open terminal".
        // { "activate task manager entry 1" = "Meta+Return"; };
    };

    # Custom command shortcuts.
    hotkeys.commands = {
      # Super+Shift+Enter: always open a new terminal window.
      launch-terminal = {
        name = "Launch Zellij";
        key = "Meta+Shift+Return";
        command = "zellij terminal";
      };
    };

    # Default terminal for Dolphin's "Open Terminal Here", KRunner, etc.
    # `zellij terminal` is zellij's own standalone terminal emulator
    # (distinct from `zellij` alone, which attaches/multiplexes inside
    # whatever terminal it's run from).
    configFile.kdeglobals.General = {
      TerminalApplication = "zellij terminal";
      TerminalService = "dev.zellij.Zellij.desktop";
    };

    # Maximize the Zellij terminal on open instead of relying on its own
    # fullscreen mode, which would draw over the panel. Maximizing respects
    # the panel's reserved screen space instead of covering it.
    window-rules = [{
      description = "Maximize Zellij terminal on open";
      match.window-class = {
        value = "dev.zellij.Zellij";
        type = "exact";
      };
      apply = {
        maximizehoriz = {
          value = true;
          apply = "initially";
        };
        maximizevert = {
          value = true;
          apply = "initially";
        };
      };
    }];
  };
}
