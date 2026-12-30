# Push-to-talk dictation with voxtype (local Whisper, nothing leaves your machine).
# Hold the hotkey, speak, release, and the text is typed at your cursor.
#
# Requires the system side in configuration.nix: the `input` group (to see
# the hotkey) and hardware.uinput (to type the text).
{ pkgs, ... }:

let
  # The Whisper model, pinned by hash like any other package.
  # Other sizes: tiny.en, base.en (faster), medium.en (more accurate, slower).
  # To switch, change the name and set hash = lib.fakeHash; the build error
  # will show you the real hash to paste in.
  model = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.en.bin";
    hash = "sha256-xhONbVjsyDIgl+D5h8MvG+i7ChhTKj+I9zTRu/nEHl0=";
  };

  # Plain pkgs.voxtype builds whisper.cpp CPU-only, which is painfully slow
  # for anything more than a sentence. This machine has an AMD GPU (Polaris,
  # RX 480/580-class) and Mesa's RADV Vulkan driver is already enabled via
  # hardware.graphics, so build with Vulkan support to offload inference to
  # the GPU instead.
  voxtype = pkgs.voxtype.override { vulkanSupport = true; };

  # Written to ~/.config/voxtype/config.toml. Anything not listed uses
  # voxtype's default. Run `voxtype config schema` to see every option.
  # The file is read-only, so `voxtype config set` won't work; edit here.
  config = (pkgs.formats.toml { }).generate "voxtype-config.toml" {
    state_file = "auto";

    hotkey = {
      enabled = true;
      key = "RIGHTALT";        # hold Right Alt to talk
      mode = "push_to_talk";   # or "toggle": tap to start, tap to stop
    };

    audio = {
      device = "default";      # follows the system default mic
      max_duration_secs = 120;
      feedback.enabled = true; # beeps on start/stop
    };

    whisper = {
      model = "${model}";
      language = "en";
    };

    output = {
      mode = "type";               # type at the cursor
      fallback_to_clipboard = true;
    };
  };
in
{
  home.packages = [ voxtype ];

  xdg.configFile."voxtype/config.toml".source = config;

  # Keep the voxtype daemon running while you're logged in.
  systemd.user.services.voxtype = {
    Unit = {
      Description = "voxtype push-to-talk dictation";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" "pipewire.service" ];
      # Restart the daemon when the config changes.
      X-Restart-Triggers = [ "${config}" ];
    };
    Service = {
      ExecStart = "${voxtype}/bin/voxtype daemon";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
