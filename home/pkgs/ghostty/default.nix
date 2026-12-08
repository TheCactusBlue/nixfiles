{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  theme = config.custom.themes.${config.custom.currentTheme};
  inherit (theme) ui;
  inherit (config.custom.design) fonts;
in
{
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = fonts.mono;
      font-size = 11;
      # JetBrains Mono's natural line is ~1.32; nudge it to the 1.4 the
      # editors use so text has the same rhythm in every pane.
      adjust-cell-height = "6%";
      window-inherit-font-size = false;
      window-padding-x = 12;
      window-padding-y = 12;
      window-padding-balance = true;
      window-decoration = false;

      palette = attrValues (mapAttrs (name: value: name + "=" + value) theme.ansi);
      background = theme.background;
      foreground = theme.foreground;
      cursor-color = ui.blueBright;
      cursor-text = ui.base;
      cursor-style = "block";
      cursor-style-blink = false;
      selection-background = ui.highlight;
      selection-foreground = ui.text;
      split-divider-color = ui.rule;
      unfocused-split-opacity = 0.85;
    };
  };
  programs.kitty.enable = true;
  home.shellAliases = {
    imgcat = "kitten icat";
  };
}
