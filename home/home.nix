# Home Manager: everything about the `paxton` user's environment.
# Option search: https://home-manager-options.extranix.com
{ config, pkgs, ... }:

{
  home.username = "paxton";
  home.homeDirectory = "/home/paxton";

  # Like system.stateVersion: the release you started on. Don't change it.
  home.stateVersion = "26.11";

  # Other modules that make up this home configuration.
  imports = [
    ./plasma.nix
    ./voxtype.nix
  ];

  # Plain packages: installed, but their configs are left alone.
  home.packages = with pkgs; [
    neovim      # config lives in its own repo at ~/.config/nvim
    zellij
    ripgrep
    fzf
    claude-code
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  # Home Manager writes ~/.bashrc and ~/.profile, which is what makes
  # sessionVariables (and any aliases added here) take effect.
  programs.bash = {
    enable = true;
    shellAliases = {
      lg = "lazygit";
    };
  };

  # Generates ~/.config/git/config.
  programs.git = {
    enable = true;
    settings = {
      user.name = "Paxton Terry";
      user.email = "117777648+PaxtonTerryDev@users.noreply.github.com";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  # Generates ~/.config/gh/config.yml and hooks gh into git as the
  # credential helper for github.com. Your login token stays in
  # ~/.config/gh/hosts.yml, which Home Manager doesn't touch.
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };

  # Generates ~/.config/lazygit/config.yml. Add options under `settings`.
  programs.lazygit = {
    enable = true;
  };

  programs.zoxide = {
    enable = true;
  };

  # Generates ~/.config/ghostty/config. Add options under `settings`,
  # e.g. font-size = 12; theme = "catppuccin-mocha";
  # Its systemd integration makes new windows open instantly.
  programs.ghostty = {
    enable = true;
    settings = { };
  };

  # Lets Home Manager manage itself.
  programs.home-manager.enable = true;
}
