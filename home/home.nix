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
    kubectl     # cluster connection (kubeconfig) is managed locally, not by nix
    nixd              # Nix LSP, used by the nvim config
    nixfmt-rfc-style  # Nix formatter (provides the `nixfmt` command), used by the nvim config
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  # Home Manager writes ~/.bashrc and ~/.profile, which is what makes
  # sessionVariables (and any aliases added here) take effect.
  programs.bash = {
    enable = true;
    shellAliases = {
      lz = "lazygit";
      # $(hostname) is a literal shell command substitution (Nix only
      # interpolates ${...}), so it's re-evaluated per-run and always
      # matches whichever host's networking.hostName this is.
      rebuild = "sudo nixos-rebuild switch --flake /home/paxton/.config/nixos#$(hostname)";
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

  # Have zoxide take over `cd` itself (Omarchy does the same), so every
  # directory change updates its frecency database and `cd <partial-name>`
  # jumps straight to a commonly visited match.
  programs.zoxide = {
    enable = true;
    options = [ "--cmd" "cd" ];
  };

  # Generates ~/.config/starship.toml and hooks it into bash.
  # Prompt style borrowed from Omarchy.
  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      command_timeout = 200;
      format = "[$directory$git_branch$git_status]($style) $character";

      character = {
        success_symbol = "[❯](bold cyan)";
        error_symbol = "[✗](bold cyan)";
      };

      directory = {
        truncation_length = 2;
        truncation_symbol = "…/";
        repo_root_style = "bold cyan";
        repo_root_format = "[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        format = "[$branch]($style) ";
        style = "italic cyan";
      };

      git_status = {
        format = "[$all_status]($style)";
        style = "cyan";
        ahead = "⇡\${count} ";
        behind = "⇣\${count} ";
        diverged = "⇕⇡\${ahead_count}⇣\${behind_count} ";
        conflicted = " ";  # Nerd Font: conflict
        up_to_date = " ";  # Nerd Font: check
        modified = " ";    # Nerd Font: filled dot
        untracked = "? ";
        stashed = "";
        staged = "";
        renamed = "";
        deleted = "";
      };
    };
  };

  # Lets Home Manager manage itself.
  programs.home-manager.enable = true;
}
