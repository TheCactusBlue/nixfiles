{
  config,
  lib,
  pkgs,
  osConfig ? { },
  ...
}:
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui;
  design = config.custom.design;

  soft = design.chrome == "soft";

  # Every theme token becomes a GTK named colour (@blue, @surface, ...), plus
  # the frosted bar fill and the accent tint behind selected pills
  tokens =
    lib.concatStrings (lib.mapAttrsToList (name: hex: "@define-color ${name} ${hex};\n") ui)
    + ''
      @define-color glass alpha(@surface, ${toString design.glass});
      @define-color tint alpha(@blue, ${toString design.tint});
    '';

  # Pango markup for the clock tooltip calendar
  span = color: text: "<span color=\"${color}\">${text}</span>";

  # ---- Ultrawide insets -----------------------------------------------------
  #
  # On an ultrawide, modules pinned to the far edges sit well outside where
  # you're looking. Each ultrawide gets its own bar whose left/right groups are
  # pulled in to the edges of a centred 16:9 area (on the 4608x1920 Dell, about
  # 600px in from each side). The frosted strip still spans the whole edge.

  outputs = osConfig.desktop.niri.outputs or { };

  # Logical size of a configured output, or null if it has no fixed mode
  logicalSize =
    o:
    if o.mode == null then
      null
    else
      let
        dims = map lib.toInt (lib.splitString "x" (lib.head (lib.splitString "@" o.mode)));
        scale = if o.scale == null then 1.0 else o.scale;
        w = lib.elemAt dims 0 / scale;
        h = lib.elemAt dims 1 / scale;
        sideways = lib.elem o.transform [
          "90"
          "270"
          "flipped-90"
          "flipped-270"
        ];
      in
      if sideways then
        {
          w = h;
          h = w;
        }
      else
        { inherit w h; };

  insetOf =
    o:
    let
      size = logicalSize o;
    in
    if size == null then 0 else lib.max 0 (builtins.floor ((size.w - size.h * 16.0 / 9.0) / 2));

  # [ { width = 4608; inset = 597; name = "wide0"; } ... ]
  #
  # Bars are picked by logical width rather than by output name: waybar wants
  # sway's "<make> <model> <serial> (<connector>)" description, but niri's is
  # "<make> - <model> - <connector>", so there is no stable name to match.
  wideBars = lib.imap0 (i: b: b // { name = "wide${toString i}"; }) (
    lib.unique (
      lib.filter (b: b.inset > 0) (
        lib.mapAttrsToList (
          _: o:
          let
            size = logicalSize o;
          in
          {
            width = if size == null then 0 else builtins.floor (size.w + 0.5);
            inset = insetOf o;
          }
        ) outputs
      )
    )
  );

  # The soft chrome already holds its groups 6px off the edge
  edge = if soft then 6 else 0;

  insetStyle = lib.concatMapStrings (b: ''

    window#waybar.${b.name} .modules-left {
      margin-left: ${toString (b.inset + edge)}px;
    }

    window#waybar.${b.name} .modules-right {
      margin-right: ${toString (b.inset + edge)}px;
    }
  '') wideBars;

  widths = map (b: b.width) wideBars;

  # One bar per ultrawide width, plus the plain bar on anything narrower or
  # wider. (output-dimensions conditions are ANDed, so "anything but these
  # widths" takes two bars.)
  perOutput =
    bar:
    if wideBars == [ ] then
      { mainBar = bar; }
    else
      {
        mainBar = bar // {
          output-dimensions = [ "width < ${toString (lib.foldl' lib.min (lib.head widths) widths)}" ];
        };
        mainBarWider = bar // {
          output-dimensions = [ "width > ${toString (lib.foldl' lib.max (lib.head widths) widths)}" ];
        };
      }
      // lib.listToAttrs (
        map (b: {
          inherit (b) name;
          value = bar // {
            inherit (b) name;
            output-dimensions = [
              "width > ${toString (b.width - 1)}"
              "width < ${toString (b.width + 1)}"
            ];
          };
        }) wideBars
      );

  # ---- Scroll position ------------------------------------------------------

  # One dot per column on this bar's monitor, the active one in blue. Waybar
  # restarts it (restart-interval) if niri's event stream ever ends.
  scrollDots = pkgs.writeShellApplication {
    name = "niri-scroll-dots";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      # exec, so the SIGTERM waybar sends on exit or reload lands on jq itself;
      # the event stream then dies on its next write instead of lingering.
      exec jq --unbuffered -c -n \
        --arg out "''${WAYBAR_OUTPUT_NAME:?run me from waybar}" \
        --arg cur ${lib.escapeShellArg ui.blueBright} \
        --arg off ${lib.escapeShellArg ui.muted} \
        -f ${./scroll-dots.jq} \
        < <(niri msg --json event-stream)
    '';
  };
in
{
  programs.waybar = {
    enable = true;
    style =
      tokens
      + ''
        * {
          font-family: "${design.fonts.ui}", "${design.fonts.icons}", sans-serif;
        }
      ''
      + builtins.readFile (if soft then ./style-soft.css else ./style.css)
      + insetStyle
      + ''

        #custom-scroll {
          padding: 0 10px;
          font-size: 9px;
        }
      '';

    settings = perOutput (
      {
        layer = "top";
        position = "top";
        spacing = 0;
      }
      # Both chromes sit flush on the top edge; soft pills need a little more height
      // {
        height = if soft then 34 else 30;
      }
      // {

        modules-left = [
          "niri/workspaces"
        ];
        modules-center = [
          "custom/scroll"
          "niri/window"
        ];
        modules-right = [
          "idle_inhibitor"
          "pulseaudio"
          "bluetooth"
          "network"
          "power-profiles-daemon"
          "cpu"
          "memory"
          "temperature"
          "niri/language"
          "tray"
          "clock"
          "custom/power"
        ];

        # Icons lead their value everywhere, like the prompt: <icon> <value>

        "niri/workspaces" = {
          # {value} is the workspace name, or its index on this monitor
          format = "{value} {windows}";
          format-window-separator = " ";
          window-rewrite-default = "";
          window-rewrite = {
            "app_id<firefox>" = "";
            "app_id<discord>" = "";
            "app_id<obsidian>" = "󰹕";
            "app_id<dev\\.zed\\.Zed>" = "󰅩";
            "app_id<code>" = "󰨞";
          };
        };

        "niri/window" = {
          format = "{title}";
          max-length = 80;
          separate-outputs = true;
        };

        idle_inhibitor = {
          format = "{icon}";
          format-icons = {
            activated = "";
            deactivated = "";
          };
          tooltip-format-activated = "Staying awake";
          tooltip-format-deactivated = "Screen sleeps when idle";
        };

        pulseaudio = {
          format = "{icon} {volume}%  {format_source}";
          format-bluetooth = "{icon} {volume}%  {format_source}";
          format-bluetooth-muted = " Muted  {format_source}";
          format-muted = " Muted  {format_source}";
          format-source = " {volume}%";
          format-source-muted = "";
          format-icons = {
            headphone = "";
            hands-free = "";
            headset = "";
            phone = "";
            portable = "";
            car = "";
            default = [
              ""
              ""
              ""
            ];
          };
          on-click = "pwvucontrol";
        };

        bluetooth = {
          format = "";
          format-disabled = "";
          format-off = "";
          format-connected = " {device_alias}";
          format-connected-battery = " {device_alias} {device_battery_percentage}%";
          tooltip-format = "{controller_alias}\t{controller_address}\n\n{num_connections} connected";
          tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
          tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_address}\t{device_battery_percentage}%";
          on-click = "blueman-manager";
        };

        network = {
          format-wifi = " {essid}";
          format-ethernet = " {ipaddr}";
          format-linked = " No address";
          format-disconnected = " Offline";
          tooltip-format-wifi = "{essid} at {signalStrength}%\n{ifname} {ipaddr}/{cidr} via {gwaddr}";
          tooltip-format = "{ifname} {ipaddr}/{cidr} via {gwaddr}";
          format-alt = "{ifname} {ipaddr}/{cidr}";
        };

        power-profiles-daemon = {
          format = "{icon}";
          tooltip-format = "Power profile: {profile}\nDriver: {driver}";
          format-icons = {
            default = "";
            performance = "";
            balanced = "";
            power-saver = "";
          };
        };

        cpu = {
          format = " {usage}%";
          interval = 5;
          tooltip = false;
        };

        memory = {
          format = "󰍛 {percentage}%";
          tooltip-format = "{used:0.1f} of {total:0.1f} GiB used";
        };

        temperature = {
          critical-threshold = 80;
          format = "{icon} {temperatureC}°";
          format-icons = [
            ""
            ""
            ""
          ];
        };

        "niri/language" = {
          format = " {short}";
        };

        tray = {
          icon-size = 15;
          spacing = 8;
        };

        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%A, %-d %B  %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
          calendar = {
            mode = "month";
            format = {
              months = span ui.text "<b>{}</b>";
              weekdays = span ui.muted "{}";
              days = span ui.subtext "{}";
              today = span ui.blueBright "<b><u>{}</u></b>";
            };
          };
        };

        "custom/power" = {
          format = "⏻";
          tooltip = false;
          menu = "on-click";
          menu-file = "${config.xdg.configHome}/waybar/power_menu.xml";
          menu-actions = {
            lock = "hyprlock";
            suspend = "systemctl suspend";
            reboot = "systemctl reboot";
            shutdown = "systemctl poweroff";
          };
        };

        "custom/scroll" = {
          exec = lib.getExe scrollDots;
          return-type = "json";
          restart-interval = 5;
        };
      }
    );
  };

  xdg.configFile."waybar/power_menu.xml".text = ''
    <?xml version="1.0" encoding="UTF-8"?>
    <interface>
      <object class="GtkMenu" id="menu">
        <child><object class="GtkMenuItem" id="lock"><property name="label">Lock</property></object></child>
        <child><object class="GtkMenuItem" id="suspend"><property name="label">Suspend</property></object></child>
        <child><object class="GtkSeparatorMenuItem" id="delimiter"/></child>
        <child><object class="GtkMenuItem" id="reboot"><property name="label">Restart</property></object></child>
        <child><object class="GtkMenuItem" id="shutdown"><property name="label">Shut down</property></object></child>
      </object>
    </interface>
  '';
}
