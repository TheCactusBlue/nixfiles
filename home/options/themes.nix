{ lib, pkgs, ... }:

with lib;

let
  # Semantic UI tokens. Every app on the desktop (bar, launcher, lock screen,
  # window borders, GTK, prompt, statusline, editors) reads these instead of
  # hardcoding hex, so switching `custom.currentTheme` restyles everything.
  #
  # Colour roles are fixed across apps:
  #   blue    — focus / active / primary action (focused window, active workspace,
  #             selected launcher row, git branch, cursor)
  #   cyan    — location (working directory)
  #   purple  — change / state (dirty tree, context usage, staged edits)
  #   magenta — errors and urgency (failed command, urgent workspace, bad password)
  #
  # `<colour>` is a fill (a background with `onFill`/`onCyan` text on top);
  # `<colour>Bright` is the same hue tuned to be read as text on `base`.
  uiOptions = {
    page = "Deepest background, behind cells (gaps, bar backing)";
    base = "Window / terminal background";
    surface = "Raised cell (bar modules, panels, input fields)";
    raised = "Hover and neutral emphasis";
    highlight = "Neutral selection";
    rule = "1px separators and inactive borders";
    text = "Primary text";
    subtext = "Secondary text";
    muted = "Dim text: comments, placeholders, hints";
    blue = "Focus / active fill";
    blueBright = "Focus as text";
    cyan = "Location fill";
    cyanBright = "Location as text";
    purple = "Change / state fill";
    purpleBright = "Change as text";
    magenta = "Error / urgent fill";
    magentaBright = "Error as text";
    onFill = "Text on blue, purple and magenta fills";
    onCyan = "Text on cyan fills";
  };

  syntaxOptions = [
    "comment"
    "keyword"
    "function"
    "type"
    "string"
    "number"
    "property"
    "operator"
    "variable"
  ];

  themeModule =
    { config, ... }:
    let
      a = config.ansi;
    in
    {
      options = {
        ansi = mkOption {
          type = types.attrsOf types.str;
          description = "ANSI terminal color definitions (0-15)";
        };

        vscode = mkOption {
          type = types.str;
          description = "VSCode theme name (a base theme when `ui` overrides are applied)";
          example = "Tokyo Night";
        };

        vscodePkg = mkOption {
          type = types.nullOr types.package;
          description = "VSCode extension package to install for this theme";
          default = null;
        };

        zed = mkOption {
          type = types.nullOr types.str;
          description = "Zed theme name; null uses the generated theme built from `ui`";
          default = null;
        };

        foreground = mkOption {
          type = types.str;
          description = "Default foreground color";
        };

        background = mkOption {
          type = types.str;
          description = "Default background color";
        };

        # Themes that predate the token system get serviceable defaults
        # derived from their ANSI palette.
        ui = mapAttrs (
          name: description:
          mkOption {
            type = types.str;
            inherit description;
          }
        ) uiOptions;

        syntax = genAttrs syntaxOptions (
          name:
          mkOption {
            type = types.str;
            description = "Syntax colour for ${name}";
          }
        );
      };

      config = {
        ui = mapAttrs (_: mkDefault) {
          page = a."0";
          base = config.background;
          surface = a."0";
          raised = a."8";
          highlight = a."8";
          rule = a."8";
          text = config.foreground;
          subtext = a."7";
          muted = a."8";
          blue = a."4";
          blueBright = a."12";
          cyan = a."6";
          cyanBright = a."14";
          purple = a."5";
          purpleBright = a."13";
          magenta = a."1";
          magentaBright = a."9";
          onFill = a."0";
          onCyan = a."0";
        };
        syntax = mapAttrs (_: mkDefault) {
          comment = a."8";
          keyword = a."5";
          function = a."4";
          type = a."6";
          string = a."2";
          number = a."3";
          property = a."12";
          operator = a."7";
          variable = config.foreground;
        };
      };
    };
in
{
  options.custom.themes = mkOption {
    type = types.attrsOf (types.submodule themeModule);
    description = "Theme definitions with ANSI colors, UI tokens, syntax colours and editor theme names";
    default =
      let
        themes = [
          "mikoto"
          "one-dark"
          "tokyo-night"
        ];
      in
      listToAttrs (
        map (x: {
          name = x;
          value = import (../themes + "/${x}.nix") { inherit pkgs; };
        }) themes
      );
  };

  options.custom.currentTheme = mkOption {
    type = types.str;
    description = "Currently selected theme name";
    default = "mikoto";
    example = "tokyo-night";
  };

  # Theme-independent design constants: type and geometry.
  options.custom.design = {
    fonts = {
      ui = mkOption {
        type = types.str;
        default = "Outfit";
        description = "Interface chrome: bar, lock screen, GTK";
      };
      mono = mkOption {
        type = types.str;
        default = "JetBrainsMono Nerd Font Mono";
        description = "Anything you type into: terminal, editors, launcher, prompt";
      };
      display = mkOption {
        type = types.str;
        default = "Zen Kaku Gothic New";
        description = "Display type: the lock-screen clock";
      };
      icons = mkOption {
        type = types.str;
        default = "Symbols Nerd Font";
        description = "Icon glyph fallback for proportional UI text";
      };
      size = mkOption {
        type = types.int;
        default = 14;
        description = "Base size in px for editors and launcher";
      };
      lineHeight = mkOption {
        type = types.float;
        default = 1.4;
        description = "Line height multiplier for editors and editor terminals";
      };
    };
    radius = mkOption {
      type = types.int;
      default = 0;
      description = "Corner radius for windows and every surface. Mikoto cells are square.";
    };
    border = mkOption {
      type = types.int;
      default = 2;
      description = "Window border width in px";
    };
    gap = mkOption {
      type = types.int;
      default = 4;
      description = "Space between windows in px (twice Hyprland's gaps_in)";
    };
    margin = mkOption {
      type = types.int;
      default = 10;
      description = "Space between windows and screen edges / bar";
    };
  };
}
