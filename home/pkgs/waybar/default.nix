{
  config,
  lib,
  pkgs,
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
      + builtins.readFile (if soft then ./style-soft.css else ./style.css);

    settings.mainBar = {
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
        "hyprland/workspaces"
        "hyprland/submap"
      ];
      modules-center = [ "hyprland/window" ];
      modules-right = [
        "idle_inhibitor"
        "pulseaudio"
        "bluetooth"
        "network"
        "power-profiles-daemon"
        "cpu"
        "memory"
        "temperature"
        "hyprland/language"
        "tray"
        "clock"
        "custom/power"
      ];

      # Icons lead their value everywhere, like the prompt: <icon> <value>

      "hyprland/workspaces" = {
        format = "{name} {windows}";
        format-window-separator = " ";
        window-rewrite-default = "";
        window-rewrite = {
          "class<firefox>" = "";
          "class<discord>" = "";
          "class<obsidian>" = "󰹕";
          "class<dev.zed.Zed>" = "󰅩";
          "code" = "󰨞";
        };
      };

      "hyprland/submap" = {
        format = "{}";
        tooltip = false;
      };

      "hyprland/window" = {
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

      "hyprland/language" = {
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
    };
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
