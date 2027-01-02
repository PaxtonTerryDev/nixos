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
    kubectl     
    nixd              
    nixfmt
    mise
    docker
    lazydocker
    godot_4_8
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  # Global Claude Code rules, applied across every project on every host.
  home.file.".claude/CLAUDE.md".text = ''
    # Global rules

    - Do not add comments to code unless it uses something in a non-standard way.
    - Git commit messages: subject line only, no description/body.
  '';

  # Home Manager writes ~/.bashrc and ~/.profile, which is what makes
  # sessionVariables (and any aliases added here) take effect.
  programs.bash = {
    enable = true;
    shellAliases = {
      lz = "lazygit";
      ld = "lazydocker";
      n = "nvim .";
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
      init.defaultBranch = "master";
      push.autoSetupRemote = true;
      push.followTags = true;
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

  # Auto-loads each project's `flake.nix` devShell on `cd` (see ../templates),
  # so LSP servers and pinned toolchains are on PATH before nvim even starts.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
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
      format = "[$directory\${custom.git_branch}]($style) $character";

      character = {
        success_symbol = "[❯](bold cyan)";
        error_symbol = "[❯](bold cyan)";
      };

      directory = {
        truncation_length = 2;
        truncation_symbol = "…/";
        repo_root_style = "bold cyan";
        repo_root_format = "[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
      };

      # Disabled in favor of the custom module below, which colors the
      # branch name by repo status instead of a single static style.
      git_branch.disabled = true;

      # Colors the branch name itself: red on conflicts, yellow when the
      # working tree is dirty, cyan when clean but ahead/behind upstream,
      # green when clean and in sync.
      custom.git_branch = {
        command = ''
          branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
          if [ -z "$branch" ]; then
            exit 1
          fi
          status="$(git status --porcelain 2>/dev/null)"
          if printf '%s' "$status" | grep -qE '^(UU|AA|DD|AU|UA|DU|UD)'; then
            color=31
          elif [ -n "$status" ]; then
            color=33
          else
            ahead="$(git rev-list --count 'HEAD@{u}..HEAD' 2>/dev/null)"
            behind="$(git rev-list --count 'HEAD..HEAD@{u}' 2>/dev/null)"
            if [ "''${ahead:-0}" != "0" ] || [ "''${behind:-0}" != "0" ]; then
              color=36
            else
              color=32
            fi
          fi
          printf "\033[1;%sm%s\033[0m" "$color" "$branch"
        '';
        when = "git rev-parse --is-inside-work-tree";
        format = "[$output]($style)";
        style = "";
      };
    };
  };

  # Lets Home Manager manage itself.
  programs.home-manager.enable = true;
}
