{
  lib,
  pkgs,
  config,
  ...
}:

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

        mode = mkOption {
          type = types.enum [
            "dark"
            "light"
          ];
          default = "dark";
          description = "Light or dark: drives GTK's colour scheme and editor appearance";
        };

        counterpart = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            The same theme in the opposite mode. When set, a Home Manager
            specialisation is built for it and `theme-toggle` switches between them.
          '';
          example = "ajisai-light";
        };

        design = mkOption {
          type = types.attrsOf types.anything;
          default = { };
          description = "Overrides for `custom.design` (geometry, chrome, shadow) while this theme is active";
          example = {
            radius = 12;
            border = 0;
          };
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
          "ajisai"
          "ajisai-light"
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

  # Design constants: type and geometry. Fonts are shared by every theme; the
  # rest default to Mikoto's square cells and a theme's `design` attribute
  # overrides them (see `config` at the end of this file).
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
        description = "Code only: terminal, editors, prompt. The launcher and lock screen use `ui`.";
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
    chrome = mkOption {
      type = types.enum [
        "cells"
        "soft"
      ];
      default = "cells";
      description = ''
        Shape language for the bar and launcher. `cells`: square cells on 1px
        rules with solid accent fills. `soft`: a floating rounded bar of pills
        with tinted selections.
      '';
    };
    glass = mkOption {
      type = types.float;
      default = 0.96;
      description = "Opacity of floating chrome (bar, launcher); Hyprland blurs what shows through";
    };
    tint = mkOption {
      type = types.float;
      default = 0.22;
      description = "Opacity of accent tints behind selected items in `soft` chrome";
    };
    dimInactive = mkOption {
      type = types.float;
      default = 0.0;
      description = "How much to darken unfocused windows; 0 disables";
    };
    shadow = {
      enabled = mkOption {
        type = types.bool;
        default = false;
        description = "Window shadows. With a zero border, the shadow is what marks focus.";
      };
      range = mkOption {
        type = types.int;
        default = 4;
        description = "Shadow blur radius in px";
      };
      renderPower = mkOption {
        type = types.int;
        default = 3;
        description = "Shadow falloff, 1 (soft) to 4 (tight)";
      };
      offset = mkOption {
        type = types.listOf types.int;
        default = [
          0
          0
        ];
        description = "Shadow offset as [ x y ] in px";
      };
      color = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Focused window shadow as #rrggbbaa; null derives it from `page`";
      };
      colorInactive = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Unfocused window shadow as #rrggbbaa; null uses `color`";
      };
    };
  };

  config =
    let
      theme = config.custom.themes.${config.custom.currentTheme};
    in
    {
      custom.design = mapAttrs (_: mkDefault) theme.design;

      # The opposite mode is pre-built so switching needs no rebuild. Nested
      # specialisations are cleared by Home Manager, so this doesn't recurse.
      specialisation = mkIf (theme.counterpart != null) {
        theme-counterpart.configuration.custom.currentTheme = mkForce theme.counterpart;
      };
    };
}
