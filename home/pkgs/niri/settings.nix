{
  lib,
  config,
  pkgs,
  osConfig,
  ...
}:
let
  # niri reads KDL from ~/.config/niri/config.kdl and live-reloads it when the
  # file (or the Home Manager symlink to it) changes. Home Manager has no niri
  # module, so the config is rendered here as text. `niri validate` checks it
  # at build time, so a typo fails the rebuild instead of the next login.
  # Reference: https://niri-wm.github.io/niri/Configuration:-Introduction

  inherit (config.custom.themes.${config.custom.currentTheme}) ui;
  design = config.custom.design;

  # KDL string literal. JSON escaping is valid KDL.
  str = builtins.toJSON;
  # Space-separated string arguments: spawn "wpctl" "set-mute" ...
  args = lib.concatMapStringsSep " " str;
  num = n: if builtins.isFloat n then lib.strings.floatToString n else toString n;

  # Programs
  terminal = "ghostty";
  fileManager = "nautilus";
  menu = [
    "wofi"
    "--show"
    "drun"
  ];
  jq = lib.getExe pkgs.jq;

  # A bind line: `Mod+Q { close-window; }`, with optional properties
  # (`allow-when-locked=true`, `hotkey-overlay-title="..."`, ...).
  bindWith =
    props: key: action:
    "${key}${lib.concatStrings (map (p: " " + p) props)} { ${action}; }";
  bind = bindWith [ ];
  titled = title: bindWith [ "hotkey-overlay-title=${str title}" ];
  spawn = cmd: "spawn ${args cmd}";
  spawnSh = cmd: "spawn-sh ${str cmd}";
  whenLocked = bindWith [ "allow-when-locked=true" ];

  # ---- Outputs --------------------------------------------------------------

  outputs = lib.concatStrings (
    lib.mapAttrsToList (
      name: o:
      ''
        output ${str name} {
      ''
      + lib.optionalString (o.mode != null) "    mode ${str o.mode}\n"
      + lib.optionalString (o.scale != null) "    scale ${num o.scale}\n"
      + lib.optionalString (o.transform != null) "    transform ${str o.transform}\n"
      + lib.optionalString (
        o.position != null
      ) "    position x=${toString o.position.x} y=${toString o.position.y}\n"
      + lib.optionalString (o.extraConfig != "") (
        lib.concatMapStrings (l: "    ${l}\n") (lib.splitString "\n" (lib.removeSuffix "\n" o.extraConfig))
      )
      + ''
        }
      ''
    ) osConfig.desktop.niri.outputs
  );

  # ---- Window chrome --------------------------------------------------------

  # Hyprland's gaps_in was half a gap on each window; niri's `gaps` is the full
  # space between windows *and* to the screen edge. Struts add the rest of the
  # outer margin on top, so edges still sit `margin` from the windows.
  strut = lib.max 0 (design.margin - design.gap);

  # Mikoto: square cells ruled by a border, the focused one charged with a
  # blue→cyan gradient. Ajisai (border = 0): no rule at all, focus is depth.
  border =
    if design.border > 0 then
      ''
        border {
                width ${toString design.border}
                active-gradient from=${str ui.blue} to=${str ui.cyan} angle=135
                inactive-color ${str ui.rule}
                urgent-color ${str ui.magenta}
            }''
    else
      ''
        border {
                off
            }'';

  shadow =
    if design.shadow.enabled then
      let
        color = if design.shadow.color != null then design.shadow.color else "${ui.page}ee";
        x = builtins.elemAt design.shadow.offset 0;
        y = builtins.elemAt design.shadow.offset 1;
      in
      ''
        shadow {
                on
                softness ${toString design.shadow.range}
                spread 0
                offset x=${toString x} y=${toString y}
                color ${str color}
      ''
      + lib.optionalString (design.shadow.colorInactive != null) ''
        ${"        "}inactive-color ${str design.shadow.colorInactive}
      ''
      + "    }"
    else
      ''
        shadow {
                off
            }'';

  # ---- Binds ----------------------------------------------------------------

  workspaceBinds = lib.concatMap (
    i:
    let
      key = toString (lib.mod i 10);
    in
    [
      (bind "Mod+${key}" "focus-workspace ${toString i}")
      (bind "Mod+Shift+${key}" "move-window-to-workspace ${toString i}")
    ]
  ) (lib.range 1 10);

  binds = [
    "// Programs"
    (titled "Terminal" "Mod+Return" (spawn [ terminal ]))
    (titled "Launcher" "Mod+P" (spawn menu))
    (titled "Files" "Mod+E" (spawn [ fileManager ]))
    (titled "Light/dark theme" "Mod+Shift+T" (spawn [ "theme-toggle" ]))

    "// Windows"
    (bindWith [ "repeat=false" ] "Mod+Q" "close-window")
    # No native kill; SIGKILL the focused window's process instead
    (titled "Force kill window" "Mod+Shift+Q" (
      spawnSh "kill -9 \"$(niri msg --json focused-window | ${jq} .pid)\""
    ))
    (bind "Mod+V" "toggle-window-floating")
    (bind "Mod+Shift+V" "switch-focus-between-floating-and-tiling")
    (bind "Mod+F" "maximize-column")
    (bind "Mod+Shift+F" "fullscreen-window")
    (bind "Mod+Ctrl+F" "expand-column-to-available-width")
    (bind "Mod+W" "toggle-column-tabbed-display")

    "// Focus. Left/right walk the strip of columns and spill over onto the"
    "// next monitor at either end; up/down walk a column, then workspaces."
    (bind "Mod+Left" "focus-column-or-monitor-left")
    (bind "Mod+Right" "focus-column-or-monitor-right")
    (bind "Mod+Up" "focus-window-or-workspace-up")
    (bind "Mod+Down" "focus-window-or-workspace-down")
    (bind "Mod+Home" "focus-column-first")
    (bind "Mod+End" "focus-column-last")
    (bind "Mod+Tab" "focus-workspace-previous")

    "// Moving: the same directions with Ctrl carry the window along"
    (bind "Mod+Ctrl+Left" "move-column-left-or-to-monitor-left")
    (bind "Mod+Ctrl+Right" "move-column-right-or-to-monitor-right")
    (bind "Mod+Ctrl+Up" "move-window-up-or-to-workspace-up")
    (bind "Mod+Ctrl+Down" "move-window-down-or-to-workspace-down")
    (bind "Mod+Ctrl+Home" "move-column-to-first")
    (bind "Mod+Ctrl+End" "move-column-to-last")
    (bind "Mod+Shift+Left" "move-column-to-monitor-left")
    (bind "Mod+Shift+Right" "move-column-to-monitor-right")
    (bind "Mod+Shift+Up" "move-workspace-up")
    (bind "Mod+Shift+Down" "move-workspace-down")
    # Sends this monitor's workspace to the other one
    (bind "Mod+D" "move-workspace-to-monitor-next")

    "// Columns: stack windows into one column, or pull them back out"
    (bind "Mod+BracketLeft" "consume-or-expel-window-left")
    (bind "Mod+BracketRight" "consume-or-expel-window-right")
    (bind "Mod+Comma" "consume-window-into-column")
    (bind "Mod+Period" "expel-window-from-column")

    "// Sizing. Presets cycle through quarter/third/half/two-thirds of the width."
    (bind "Mod+R" "switch-preset-column-width")
    (bind "Mod+Shift+R" "switch-preset-column-width-back")
    (bind "Mod+Ctrl+R" "reset-window-height")
    (bind "Mod+C" "center-column")
    (bind "Mod+Ctrl+C" "center-visible-columns")
    (bind "Mod+Minus" ''set-column-width "-10%"'')
    (bind "Mod+Equal" ''set-column-width "+10%"'')
    (bind "Mod+Shift+Minus" ''set-window-height "-10%"'')
    (bind "Mod+Shift+Equal" ''set-window-height "+10%"'')

    "// Workspaces 1-10 (0 is 10). Each monitor has its own vertical stack, so"
    "// these act on the focused monitor's."
  ]
  ++ workspaceBinds
  ++ [
    (bindWith [ "cooldown-ms=150" ] "Mod+WheelScrollDown" "focus-workspace-down")
    (bindWith [ "cooldown-ms=150" ] "Mod+WheelScrollUp" "focus-workspace-up")
    (bindWith [ "cooldown-ms=150" ] "Mod+Ctrl+WheelScrollDown" "move-column-to-workspace-down")
    (bindWith [ "cooldown-ms=150" ] "Mod+Ctrl+WheelScrollUp" "move-column-to-workspace-up")
    (bind "Mod+Shift+WheelScrollDown" "focus-column-right")
    (bind "Mod+Shift+WheelScrollUp" "focus-column-left")
    (bind "Mod+WheelScrollRight" "focus-column-right")
    (bind "Mod+WheelScrollLeft" "focus-column-left")

    "// Overview: every workspace zoomed out; drag windows between them"
    (bindWith [ "repeat=false" ] "Mod+O" "toggle-overview")

    "// Screenshots, to the clipboard only (screenshot-path is null)"
    (bind "Mod+Print" "screenshot-window")
    (bind "Print" "screenshot-screen")
    (bind "Mod+Shift+Print" "screenshot")

    "// Session"
    (bind "Mod+M" "quit")
    # Any input turns them back on
    (bind "Mod+Shift+L" "power-off-monitors")
    (bind "Mod+Shift+Slash" "show-hotkey-overlay")
    # Escape hatch for apps (VMs, remote desktops) that grab all shortcuts
    (bindWith [ "allow-inhibiting=false" ] "Mod+Escape" "toggle-keyboard-shortcuts-inhibit")

    "// Media keys"
    (whenLocked "XF86AudioRaiseVolume" (spawn [
      "wpctl"
      "set-volume"
      "-l"
      "1"
      "@DEFAULT_AUDIO_SINK@"
      "5%+"
    ]))
    (whenLocked "XF86AudioLowerVolume" (spawn [
      "wpctl"
      "set-volume"
      "@DEFAULT_AUDIO_SINK@"
      "5%-"
    ]))
    (whenLocked "XF86AudioMute" (spawn [
      "wpctl"
      "set-mute"
      "@DEFAULT_AUDIO_SINK@"
      "toggle"
    ]))
    (whenLocked "XF86AudioMicMute" (spawn [
      "wpctl"
      "set-mute"
      "@DEFAULT_AUDIO_SOURCE@"
      "toggle"
    ]))
    (whenLocked "XF86MonBrightnessUp" (spawn [
      "brightnessctl"
      "-e4"
      "-n2"
      "set"
      "5%+"
    ]))
    (whenLocked "XF86MonBrightnessDown" (spawn [
      "brightnessctl"
      "-e4"
      "-n2"
      "set"
      "5%-"
    ]))
    (whenLocked "XF86AudioNext" (spawn [
      "playerctl"
      "next"
    ]))
    (whenLocked "XF86AudioPause" (spawn [
      "playerctl"
      "play-pause"
    ]))
    (whenLocked "XF86AudioPlay" (spawn [
      "playerctl"
      "play-pause"
    ]))
    (whenLocked "XF86AudioPrev" (spawn [
      "playerctl"
      "previous"
    ]))
  ];

  # Window rules: { match = [ "app-id=..." ]; body = [ "open-floating true" ]; }
  # Regexes go through `str`, so write them with doubled backslashes in Nix.
  windowRule =
    { match, body }:
    ''
      window-rule {
      ${lib.concatMapStrings (m: "    match ${m}\n") match}${lib.concatMapStrings (l: "    ${l}\n") body}}
    '';

  configText = ''
    // Generated by Home Manager from home/pkgs/niri/settings.nix — edit that.

    ${outputs}
    input {
        keyboard {
            xkb {
                layout "us"
            }
        }

        mouse {
            accel-speed 0.0
        }

        touchpad {
            tap
        }

        // Hover focuses, but never scrolls the strip: a window that is only
        // partly on screen needs a click (or a key) to be brought into view.
        focus-follows-mouse max-scroll-amount="0%"
        warp-mouse-to-focus
    }

    cursor {
        xcursor-theme ${str config.home.pointerCursor.name}
        xcursor-size ${toString config.home.pointerCursor.size}
    }

    layout {
        gaps ${toString design.gap}
        struts {
            left ${toString strut}
            right ${toString strut}
            top ${toString strut}
            bottom ${toString strut}
        }

        // The ultrawide fits three columns side by side; a new window opens
        // at a third and R cycles through the presets.
        default-column-width { proportion 0.33333; }
        preset-column-widths {
            proportion 0.25
            proportion 0.33333
            proportion 0.5
            proportion 0.66667
        }
        // Scroll a newly focused column to the middle only if it wouldn't fit
        // next to the previous one, and keep a lone window in the middle
        // rather than against the left edge.
        center-focused-column "on-overflow"
        always-center-single-column

        // Transparent so the wallpaper, which lives in the backdrop (see the
        // layer rule below), shows through. The backdrop itself is the page
        // colour, which is all the Hyte gets.
        background-color "transparent"

        focus-ring {
            off
        }

        ${border}

        ${shadow}

        tab-indicator {
            active-color ${str ui.blue}
            inactive-color ${str ui.rule}
            urgent-color ${str ui.magenta}
        }

        insert-hint {
            color ${str "${ui.blue}80"}
        }
    }

    // Ask apps to drop client-side decorations so borders, shadows and
    // corner rounding are all drawn by niri around the real window edge.
    prefer-no-csd

    // Screenshots go to the clipboard only, like the old hyprshot binds
    screenshot-path null

    hotkey-overlay {
        // Mod+Shift+/ shows it on demand
        skip-at-startup
    }

    gestures {
        // The top-left corner is where the workspace buttons are
        hot-corners {
            off
        }
    }

    // Frosted glass for the bar and launcher
    blur {
        passes 3
    }

    // hyprpolkitagent, hyprpaper and the rest are systemd user services bound
    // to graphical-session.target, which niri-session starts.
    spawn-at-startup "waybar"

    ${lib.optionalString (design.radius > 0) ''
      window-rule {
          geometry-corner-radius ${toString design.radius}
          clip-to-geometry true
      }
    ''}
    ${windowRule {
      match = [ "app-id=${str "firefox$"} title=${str "^Picture-in-Picture$"}" ];
      body = [ "open-floating true" ];
    }}
    ${windowRule {
      match = [ "app-id=${str "^org\\.pulseaudio\\.pavucontrol$"}" ];
      body = [ "open-floating true" ];
    }}
    ${windowRule {
      match = [ "app-id=${str "^genshinimpact\\.exe$"}" ];
      body = [ "open-fullscreen true" ];
    }}
    ${windowRule {
      match = [
        "app-id=${str "^steam_app_2079120$"}" # Warudo
        "title=${str "^VSeeFace$"}"
      ];
      body = [ "open-floating false" ];
    }}
    // The bar only ever has the wallpaper behind it (its exclusive zone keeps
    // windows out), so the cheap xray blur is exact.
    layer-rule {
        match namespace="^waybar$"
        background-effect {
            blur true
        }
    }

    // The launcher floats over windows, so blur what's really underneath
    layer-rule {
        match namespace="^wofi$"
        geometry-corner-radius ${toString design.radius}
        background-effect {
            blur true
            xray false
        }
    }

    // Notifications float over windows like the launcher
    layer-rule {
        match namespace="^notifications$"
        geometry-corner-radius ${toString design.radius}
        background-effect {
            blur true
            xray false
        }
    }

    overview {
        backdrop-color ${str ui.page}
    }

    // The wallpaper sits in the backdrop: it stays put while workspaces
    // scroll, and stays visible behind the overview
    layer-rule {
        match layer="background"
        place-within-backdrop true
    }

    binds {
    ${lib.concatMapStrings (l: "    ${l}\n") binds}}
  '';
in
{
  xdg.configFile."niri/config.kdl".source =
    pkgs.runCommand "niri-config.kdl"
      {
        nativeBuildInputs = [ osConfig.programs.niri.package ];
        text = configText;
        passAsFile = [ "text" ];
      }
      ''
        cp "$textPath" config.kdl
        niri validate -c config.kdl
        cp config.kdl "$out"
      '';
}
