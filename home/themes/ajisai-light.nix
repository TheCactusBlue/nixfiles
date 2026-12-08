{ pkgs, ... }:
# Ajisai in daylight: the same roles on pale misty blue, accents deepened so
# they read as text on light surfaces. Geometry is shared with the dark mode;
# shadows are lighter and inactive windows dim less, since black reads muddy
# on pale backgrounds.
let
  dark = import ./ajisai.nix { inherit pkgs; };
in
{
  mode = "light";
  counterpart = "ajisai";

  vscode = "Default Light Modern";

  background = "#f5f8f9";
  foreground = "#1b2934";

  ui = {
    page = "#d7e2e6";
    base = "#f5f8f9";
    surface = "#eaf1f3";
    raised = "#dde7ea";
    highlight = "#cfdce1";
    rule = "#c9d6db";

    text = "#1b2934";
    subtext = "#4c5f6b";
    muted = "#7d8f99";

    blue = "#3d5fb8";
    blueBright = "#3554a6";
    cyan = "#2b7d93";
    cyanBright = "#226b7f";
    purple = "#6656b5";
    purpleBright = "#5a4aa6";
    magenta = "#b54a6d";
    magentaBright = "#a33f61";

    onFill = "#ffffff";
    onCyan = "#ffffff";
  };

  syntax = {
    comment = "#7d8f99";
    keyword = "#5a4aa6";
    function = "#3554a6";
    type = "#226b7f";
    string = "#3f7d4c";
    number = "#a33f61";
    property = "#3d5fb8";
    operator = "#4c5f6b";
    variable = "#1b2934";
  };

  # Light terminals: 0/8 are dark inks, 7/15 the darkest greys, so programs
  # that print "white" text still read on the pale background.
  ansi = {
    "0" = "#2a3a46";
    "1" = "#b54a6d";
    "2" = "#3f7d4c";
    "3" = "#946512";
    "4" = "#3d5fb8";
    "5" = "#6656b5";
    "6" = "#2b7d93";
    "7" = "#4c5f6b";
    "8" = "#6b7d88";
    "9" = "#a33f61";
    "10" = "#356b40";
    "11" = "#7f560e";
    "12" = "#3554a6";
    "13" = "#5a4aa6";
    "14" = "#226b7f";
    "15" = "#1b2934";
  };

  design = dark.design // {
    tint = 0.14;
    dimInactive = 0.04;
    shadow = dark.design.shadow // {
      color = "#14283c40";
      colorInactive = "#14283c1c";
    };
  };
}
