{ pkgs, ... }:
# Ajisai: hydrangea blues and violets on muted violet slate, drawn from the
# Academy City café wallpaper. Mikoto's colour roles, daylit instead of neon:
# lower contrast, tinted selections instead of solid slabs, rounded floating
# chrome, and focus shown by depth (shadow + dim) rather than an outline.
#
# Accent fills are pastel, so text on them is dark (`onFill`/`onCyan` = page).
{
  mode = "dark";
  counterpart = "ajisai-light";

  vscode = "Default Dark Modern";

  background = "#14131c";
  foreground = "#dde3ef";

  ui = {
    page = "#100f17";
    base = "#14131c";
    surface = "#1c1a25";
    raised = "#262431";
    highlight = "#312f41";
    rule = "#302e3d";

    text = "#dde3ef";
    subtext = "#9fa9c2";
    muted = "#6b7491";

    blue = "#7f9be6";
    blueBright = "#a3b8f2";
    cyan = "#6fb8cc";
    cyanBright = "#94d2e1";
    purple = "#9d90e0";
    purpleBright = "#bcb2f0";
    magenta = "#dc7f9d";
    magentaBright = "#efa2b9";

    onFill = "#100f17";
    onCyan = "#100f17";
  };

  # Cool structure, one green from the leaves for strings, rose for literals.
  syntax = {
    comment = "#6b7491";
    keyword = "#bcb2f0";
    function = "#a3b8f2";
    type = "#94d2e1";
    string = "#a8d5ae";
    number = "#efa2b9";
    property = "#b8c6f2";
    operator = "#9fa9c2";
    variable = "#dde3ef";
  };

  ansi = {
    "0" = "#1c1a25";
    "1" = "#dc7f9d";
    "2" = "#8fcf9f";
    "3" = "#e6c27a";
    "4" = "#7f9be6";
    "5" = "#9d90e0";
    "6" = "#6fb8cc";
    "7" = "#a7b0c8";
    "8" = "#5d6684";
    "9" = "#efa2b9";
    "10" = "#b3e0bd";
    "11" = "#f0d69e";
    "12" = "#a3b8f2";
    "13" = "#c4b8f2";
    "14" = "#9ad6e4";
    "15" = "#eef1f8";
  };

  design = {
    chrome = "soft";
    radius = 12;
    border = 0;
    gap = 10;
    margin = 12;
    glass = 0.84;
    tint = 0.22;
    dimInactive = 0.1;
    shadow = {
      enabled = true;
      range = 32;
      renderPower = 2;
      offset = [
        0
        10
      ];
      color = "#07060c99";
      colorInactive = "#07060c44";
    };
  };
}
