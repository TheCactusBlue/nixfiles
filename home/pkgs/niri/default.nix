{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui;
  design = config.custom.design;
  col = hex: "rgb(${lib.removePrefix "#" hex})";
  colA = hex: alpha: "rgba(${lib.removePrefix "#" hex}${alpha})";

  # Light/dark switch. A theme with a `counterpart` gets a Home Manager
  # specialisation (see home/options/themes.nix); this activates it, or goes
  # back to the base generation it came from. A rebuild always lands on the
  # base theme. Bound to SUPER+SHIFT+T.
  themeToggle = pkgs.writeShellApplication {
    name = "theme-toggle";
    runtimeInputs = with pkgs; [
      coreutils
      procps
      util-linux
      libnotify
    ];
    text = ''
      state="''${XDG_STATE_HOME:-$HOME/.local/state}"
      current=$(readlink -f "$state/home-manager/gcroots/current-home")
      saved="$state/theme-toggle/base"

      if [ -x "$current/specialisation/theme-counterpart/activate" ]; then
        mkdir -p "$(dirname "$saved")"
        echo "$current" > "$saved"
        target="$current/specialisation/theme-counterpart"
      elif [ -f "$saved" ] && [ -x "$(cat "$saved")/activate" ]; then
        target=$(cat "$saved")
      else
        notify-send "Theme" "This theme has no light or dark version to switch to."
        exit 1
      fi

      "$target/activate" --driver-version 1 > /dev/null

      # Pick up the new colours: GTK/dconf are handled by the activation
      # itself, niri reloads its config (it also notices the new symlink on
      # its own), the bar restarts and terminals reload their config.
      niri msg action load-config-file > /dev/null || true
      # Nix wraps both binaries (.waybar-wrapped), so match the command line
      pkill -f '(^|/)waybar( |$)' || true
      setsid -f waybar > /dev/null 2>&1
      pkill -USR2 -f '(^|/)ghostty( |$)' || true
    '';
  };
in
{
  imports = [
    ./gtk-fix.nix
    ./settings.nix
  ];

  # The niri session itself comes from `programs.niri` in the system config;
  # its config file is rendered in ./settings.nix. The hypr* tools below are
  # compositor-agnostic and run fine under niri.

  services.hypridle = {
    # Disabled for now: Hyprland crashed both times hypridle DPMS'd the
    # monitors off after the 30min timeout (2026-12-08). That was a Hyprland
    # crash, so this may be safe to turn back on under niri.
    enable = false;
    settings = {
      # general = {
      #   lock_cmd = "pidof hyprlock || hyprlock";
      #   before_sleep_cmd = "loginctl lock-session";
      #   after_sleep_cmd = "niri msg action power-on-monitors";
      # };
      listener = [
        {
          timeout = 1800; # 30min
          on-timeout = "niri msg action power-off-monitors";
          on-resume = "niri msg action power-on-monitors";
        }
        # {
        #   timeout = 2100; # 35min
        #   on-timeout = "loginctl lock-session";
        # }
      ];
    };
  };
  # Lock screen: the clock is the whole composition. One blue rule ties the
  # clock, date and password cell into a single block in the lower left.
  programs.hyprlock = {
    enable = true;
    settings =
      let
        x = 96; # left edge of the block
        bottom = 96; # baseline of the password cell
      in
      {
        general = {
          hide_cursor = true;
          ignore_empty_input = true;
        };

        animations = {
          enabled = true;
          bezier = "linear, 1, 1, 0, 0";
          animation = [
            "fadeIn, 1, 4, linear"
            "fadeOut, 1, 4, linear"
            "inputFieldDots, 1, 2, linear"
          ];
        };

        background = {
          monitor = "";
          path = "screenshot";
          blur_passes = 3;
          blur_size = 6;
          brightness = 0.45;
          color = col ui.page;
        };

        shape = [
          # The accent rule
          {
            monitor = "";
            size = "4, 330";
            color = col ui.blue;
            rounding = if design.radius > 0 then 2 else 0;
            border_size = 0;
            position = "${toString (x - 28)}, ${toString bottom}";
            halign = "left";
            valign = "bottom";
          }
        ];

        input-field = {
          monitor = "";
          size = "400, 52";
          outline_thickness = 2;
          rounding = design.radius;
          inner_color = colA ui.surface "e6";
          outer_color = col ui.rule;
          check_color = col ui.blue;
          fail_color = col ui.magenta;
          capslock_color = col ui.purple;
          font_color = col ui.text;
          font_family = design.fonts.ui;
          fade_on_empty = false;
          placeholder_text = "<span foreground=\"${ui.muted}\">Password</span>";
          fail_text = "<span foreground=\"${ui.magentaBright}\">$PAMFAIL</span>";
          dots_size = 0.22;
          dots_spacing = 0.4;
          dots_center = false;
          position = "${toString x}, ${toString bottom}";
          halign = "left";
          valign = "bottom";
        };

        label = [
          # Time
          {
            monitor = "";
            text = "$TIME";
            color = col ui.text;
            font_size = 150;
            font_family = "${design.fonts.display} Black";
            position = "${toString (x - 8)}, ${toString (bottom + 130)}";
            halign = "left";
            valign = "bottom";
          }
          # Date
          {
            monitor = "";
            text = ''cmd[update:60000] date +"%A, %-d %B"'';
            color = col ui.subtext;
            font_size = 20;
            font_family = design.fonts.ui;
            position = "${toString x}, ${toString (bottom + 84)}";
            halign = "left";
            valign = "bottom";
          }
          # Keyboard layout, beside the password cell
          {
            monitor = "";
            text = "$LAYOUT[en,ru]";
            color = col ui.muted;
            font_size = 13;
            font_family = design.fonts.ui;
            onclick = "niri msg action switch-layout next";
            position = "${toString (x + 420)}, ${toString (bottom + 16)}";
            halign = "left";
            valign = "bottom";
          }
        ];
      };
  };

  services.hyprpaper = {
    enable = true;
    # Matched by description since the Dell's connector name changes between
    # DP and HDMI. The HYTE gets no wallpaper (niri fills it with the theme's
    # page colour). niri describes outputs as "<make> - <model> - <connector>",
    # and hyprpaper matches `desc:` as a prefix, so leave the connector off.
    settings.wallpaper = [
      {
        monitor = "desc:Dell Inc. - DELL U5226KW";
        path = "/home/hayley/Pictures/Wallpapers/wp-upscaled.png";
      }
    ];
  };

  services.hyprpolkitagent.enable = true;

  home.packages = with pkgs; [
    themeToggle
    # Qt style for hyprpolkitagent's dialog
    hyprland-qt-support
    pavucontrol
    pwvucontrol
    nautilus
    brightnessctl
    playerctl
  ];

  # from the wiki
  home.pointerCursor = {
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };
}
