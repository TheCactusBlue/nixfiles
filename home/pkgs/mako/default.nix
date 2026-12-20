{
  lib,
  config,
  ...
}:
# Notification daemon. Without one on the session bus, apps like blueman fall
# back to their own dialog windows, which niri opens centered and which never
# dismiss themselves.
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui;
  design = config.custom.design;
  inherit (design) fonts;

  # mako takes #rrggbbaa; glass is an opacity in [0, 1]
  alpha =
    a:
    let
      hex = lib.toLower (lib.toHexString (builtins.floor (a * 255 + 0.5)));
    in
    if builtins.stringLength hex == 1 then "0${hex}" else hex;
in
{
  services.mako = {
    enable = true;
    settings = {
      anchor = "top-right";
      layer = "overlay";
      # niri blurs the whole layer surface. `margin` pads each notification
      # *inside* the surface, which made the blur spill past the card as a
      # second outline; `outer-margin` sits outside it.
      outer-margin = toString design.margin;
      margin = "0";
      padding = "12,16";
      width = 360;
      border-size = 1;
      border-radius = design.radius;
      font = "${fonts.ui} ${toString fonts.size}";
      icons = true;
      max-icon-size = 40;

      background-color = "${ui.base}${alpha design.glass}";
      text-color = ui.text;
      border-color = ui.rule;
      progress-color = "over ${ui.blue}";

      # Auto-dismiss after 5s, even when the app asks to stay up forever
      # (blueman's connect/disconnect notices do).
      default-timeout = 5000;
      ignore-timeout = true;

      "urgency=critical" = {
        border-color = ui.magenta;
        default-timeout = 0;
      };
    };
  };
}
