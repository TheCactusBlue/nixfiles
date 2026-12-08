{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui;
  design = config.custom.design;
  inherit (design) fonts;
in
{
  home.packages = with pkgs; [
    wofi
  ];

  xdg.configFile."wofi/config".text = ''
    show=drun
    mode=drun
    width=600
    height=420
    location=center
    prompt=Search apps
    term=ghostty
    insensitive=true
    allow_markup=true
    allow_images=false
    no_actions=true
    hide_scroll=true
    gtk_dark=true
    matching=fuzzy
    key_expand=Tab
  '';

  # A launcher is something you type into, so it takes the terminal face; the
  # frame, input cell and selection are the same cells as the bar.
  xdg.configFile."wofi/style.css".text = ''
    * {
      font-family: "${fonts.mono}", monospace;
      font-size: ${toString fonts.size}px;
      border: none;
      box-shadow: none;
      outline: none;
      border-radius: 0;
    }

    window {
      background-color: alpha(${ui.base}, 0.96);
      border: 1px solid ${ui.rule};
      border-radius: ${toString design.radius}px;
      color: ${ui.text};
    }

    #outer-box {
      padding: 0;
    }

    /* The prompt is its own cell, ruled off from the results */
    #input {
      background-color: ${ui.surface};
      color: ${ui.text};
      caret-color: ${ui.blueBright};
      padding: 12px 14px;
      margin: 0;
      border-bottom: 1px solid ${ui.rule};
      min-height: 0;
    }

    #input:focus {
      background-color: ${ui.surface};
    }

    #input placeholder,
    #input image {
      color: ${ui.muted};
      opacity: 1;
    }

    #scroll,
    #inner-box {
      background-color: transparent;
      margin: 0;
      padding: 6px 0;
    }

    #entry {
      background-color: transparent;
      padding: 5px 14px;
    }

    #entry:hover {
      background-color: ${ui.raised};
    }

    #entry:selected {
      background-color: ${ui.blue};
    }

    #text {
      color: ${ui.subtext};
      padding: 0;
    }

    #entry:selected #text,
    #text:selected {
      color: ${ui.onFill};
    }

    /* Fuzzy-match highlight */
    #text mark,
    #unselected mark {
      background-color: transparent;
      color: ${ui.blueBright};
      font-weight: bold;
    }

    #selected mark {
      background-color: transparent;
      color: ${ui.onFill};
      font-weight: bold;
    }
  '';
}
