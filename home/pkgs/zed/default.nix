{
  config,
  pkgs,
  lib,
  ...
}:
let
  themeName = config.custom.currentTheme;
  theme = config.custom.themes.${themeName};
  inherit (theme) ui syntax ansi;
  design = config.custom.design;

  fontFamily = design.fonts.mono;
  fontSize = design.fonts.size;
  lineHeight = {
    custom = design.fonts.lineHeight;
  };

  # Zed theme generated from the desktop tokens (same surfaces and roles as
  # VSCode, the bar and the terminal). Used unless the theme names a Zed theme.
  fg = color: { inherit color; };
  zedTheme = {
    "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
    name = themeName;
    author = "academy-city";
    themes = [
      {
        name = themeName;
        appearance = theme.mode;
        style = {
          background = ui.page;
          border = ui.rule;
          "border.variant" = ui.rule;
          "border.focused" = ui.blue;
          "border.selected" = ui.blue;
          "border.transparent" = "#00000000";
          "border.disabled" = ui.rule;
          "elevated_surface.background" = ui.surface;
          "surface.background" = ui.page;
          "element.background" = ui.surface;
          "element.hover" = ui.raised;
          "element.active" = ui.highlight;
          "element.selected" = ui.highlight;
          "element.disabled" = ui.surface;
          "ghost_element.background" = "#00000000";
          "ghost_element.hover" = ui.raised;
          "ghost_element.active" = ui.highlight;
          "ghost_element.selected" = ui.highlight;
          "drop_target.background" = "${ui.blue}33";
          text = ui.text;
          "text.muted" = ui.subtext;
          "text.placeholder" = ui.muted;
          "text.disabled" = ui.muted;
          "text.accent" = ui.blueBright;
          icon = ui.subtext;
          "icon.muted" = ui.muted;
          "icon.disabled" = ui.highlight;
          "icon.placeholder" = ui.muted;
          "icon.accent" = ui.blueBright;
          "status_bar.background" = ui.page;
          "title_bar.background" = ui.page;
          "title_bar.inactive_background" = ui.page;
          "toolbar.background" = ui.base;
          "tab_bar.background" = ui.page;
          "tab.inactive_background" = ui.page;
          "tab.active_background" = ui.base;
          "search.match_background" = "${ui.purple}66";
          "panel.background" = ui.page;
          "panel.focused_border" = ui.blue;
          "pane.focused_border" = ui.blue;
          "pane_group.border" = ui.rule;
          "scrollbar.thumb.background" = "${ui.highlight}aa";
          "scrollbar.thumb.hover_background" = ui.highlight;
          "scrollbar.thumb.border" = "#00000000";
          "scrollbar.track.background" = "#00000000";
          "scrollbar.track.border" = "#00000000";
          "editor.foreground" = ui.text;
          "editor.background" = ui.base;
          "editor.gutter.background" = ui.base;
          "editor.subheader.background" = ui.surface;
          "editor.active_line.background" = ui.surface;
          "editor.highlighted_line.background" = ui.surface;
          "editor.line_number" = ui.highlight;
          "editor.active_line_number" = ui.subtext;
          "editor.invisible" = ui.highlight;
          "editor.wrap_guide" = ui.surface;
          "editor.active_wrap_guide" = ui.raised;
          "editor.indent_guide" = ui.surface;
          "editor.indent_guide_active" = ui.highlight;
          "editor.document_highlight.read_background" = "${ui.blue}26";
          "editor.document_highlight.write_background" = "${ui.blue}3a";
          "terminal.background" = ui.base;
          "terminal.foreground" = theme.foreground;
          "terminal.bright_foreground" = ansi."15";
          "terminal.dim_foreground" = ui.subtext;
          "terminal.ansi.black" = ansi."0";
          "terminal.ansi.red" = ansi."1";
          "terminal.ansi.green" = ansi."2";
          "terminal.ansi.yellow" = ansi."3";
          "terminal.ansi.blue" = ansi."4";
          "terminal.ansi.magenta" = ansi."5";
          "terminal.ansi.cyan" = ansi."6";
          "terminal.ansi.white" = ansi."7";
          "terminal.ansi.bright_black" = ansi."8";
          "terminal.ansi.bright_red" = ansi."9";
          "terminal.ansi.bright_green" = ansi."10";
          "terminal.ansi.bright_yellow" = ansi."11";
          "terminal.ansi.bright_blue" = ansi."12";
          "terminal.ansi.bright_magenta" = ansi."13";
          "terminal.ansi.bright_cyan" = ansi."14";
          "terminal.ansi.bright_white" = ansi."15";
          "link_text.hover" = ui.blueBright;
          created = ansi."2";
          modified = ui.purpleBright;
          deleted = ui.magentaBright;
          conflict = ansi."3";
          error = ui.magentaBright;
          warning = ansi."3";
          info = ui.cyanBright;
          hint = ui.muted;
          success = ansi."2";
          ignored = ui.muted;
          hidden = ui.muted;
          renamed = ui.cyanBright;
          unreachable = ui.muted;
          predictive = ui.muted;
          accents = [
            ui.blueBright
            ui.purpleBright
            ui.cyanBright
          ];
          players = [
            {
              cursor = ui.blueBright;
              background = ui.blue;
              selection = "${ui.blue}55";
            }
          ];
          syntax = {
            comment = (fg syntax.comment) // {
              font_style = "italic";
            };
            "comment.doc" = (fg syntax.comment) // {
              font_style = "italic";
            };
            keyword = fg syntax.keyword;
            function = fg syntax.function;
            "function.method" = fg syntax.function;
            constructor = fg syntax.type;
            type = fg syntax.type;
            string = fg syntax.string;
            "string.escape" = fg syntax.number;
            "string.special" = fg syntax.number;
            "string.regex" = fg syntax.number;
            number = fg syntax.number;
            boolean = fg syntax.number;
            constant = fg syntax.number;
            property = fg syntax.property;
            attribute = fg syntax.property;
            tag = fg syntax.property;
            label = fg syntax.property;
            operator = fg syntax.operator;
            punctuation = fg syntax.operator;
            "punctuation.bracket" = fg syntax.operator;
            "punctuation.delimiter" = fg syntax.operator;
            variable = fg syntax.variable;
            "variable.special" = fg syntax.keyword;
            title = (fg ui.text) // {
              font_weight = 700;
            };
            emphasis = fg ui.blueBright;
            "emphasis.strong" = (fg ui.blueBright) // {
              font_weight = 700;
            };
            link_text = fg ui.cyanBright;
            link_uri = fg ui.cyanBright;
            embedded = fg ui.text;
          };
        };
      }
    ];
  };
  prettierLanguages = [
    "JavaScript"
    "JSX"
    "TypeScript"
    "TSX"
    "HTML"
    "CSS"
    "Svelte"
    "JSON"
    "JSONC"
  ];
in
{
  programs.zed-editor = {
    enable = true;

    themes.${themeName} = zedTheme;

    extensions = [
      "nix"
      "docker"
      "dockerfile"
      "mdx"
      "toml"
    ];

    userSettings = {
      autosave = "on_focus_change";
      format_on_save = "on";
      soft_wrap = "editor_width";
      icon_theme = "Material Icon Theme";

      theme = if theme.zed != null then theme.zed else themeName;

      buffer_font_family = fontFamily;
      buffer_font_size = fontSize;
      buffer_font_weight = 400;
      buffer_font_features = {
        calt = true;
      };
      buffer_line_height = lineHeight;

      terminal = {
        font_family = fontFamily;
        font_size = fontSize;
        line_height = lineHeight;
      };

      inlay_hints = {
        enabled = false;
      };

      languages = lib.listToAttrs (
        map (lang: {
          name = lang;
          value = {
            formatter = "prettier";
            tab_size = 2;
          };
        }) prettierLanguages
      );
    };
  };
}
