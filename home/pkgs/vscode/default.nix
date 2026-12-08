{
  config,
  pkgs,
  lib,
  ...
}:
with lib;
let
  # Get all theme packages that are not null
  theme = config.custom.themes.${config.custom.currentTheme};
  inherit (theme) ui syntax;
  design = config.custom.design;

  # Mikoto has no published VSCode theme: restyle the base theme from tokens.
  # Surfaces step from page (editor) up to raised (hover); 1px rules everywhere.
  workbenchColors = {
    "focusBorder" = ui.blue;
    "foreground" = ui.subtext;
    "descriptionForeground" = ui.muted;
    "errorForeground" = ui.magentaBright;
    "widget.border" = ui.rule;
    "selection.background" = ui.highlight;
    "icon.foreground" = ui.subtext;

    "editor.background" = ui.base;
    "editor.foreground" = ui.text;
    "editorLineNumber.foreground" = ui.highlight;
    "editorLineNumber.activeForeground" = ui.subtext;
    "editorCursor.foreground" = ui.blueBright;
    "editor.selectionBackground" = "${ui.blue}55";
    "editor.inactiveSelectionBackground" = "${ui.blue}2a";
    "editor.selectionHighlightBackground" = "${ui.blue}26";
    "editor.wordHighlightBackground" = "${ui.highlight}";
    "editor.findMatchBackground" = "${ui.purple}88";
    "editor.findMatchHighlightBackground" = "${ui.purple}3a";
    "editor.lineHighlightBackground" = ui.surface;
    "editor.lineHighlightBorder" = "#00000000";
    "editorIndentGuide.background1" = ui.surface;
    "editorIndentGuide.activeBackground1" = ui.highlight;
    "editorWhitespace.foreground" = ui.highlight;
    "editorRuler.foreground" = ui.surface;
    "editorBracketMatch.background" = "${ui.blue}33";
    "editorBracketMatch.border" = "#00000000";
    "editorError.foreground" = ui.magentaBright;
    "editorWarning.foreground" = theme.ansi."3";
    "editorInfo.foreground" = ui.cyanBright;
    "editorGutter.addedBackground" = theme.ansi."2";
    "editorGutter.modifiedBackground" = ui.purpleBright;
    "editorGutter.deletedBackground" = ui.magentaBright;
    "editorWidget.background" = ui.surface;
    "editorWidget.border" = ui.rule;
    "editorSuggestWidget.background" = ui.surface;
    "editorSuggestWidget.border" = ui.rule;
    "editorSuggestWidget.selectedBackground" = ui.blue;
    "editorSuggestWidget.selectedForeground" = ui.onFill;
    "editorSuggestWidget.highlightForeground" = ui.blueBright;
    "editorHoverWidget.background" = ui.surface;
    "editorHoverWidget.border" = ui.rule;
    "editorGroup.border" = ui.rule;
    "editorGroupHeader.tabsBackground" = ui.page;
    "editorGroupHeader.tabsBorder" = ui.rule;

    "tab.activeBackground" = ui.base;
    "tab.activeForeground" = ui.text;
    "tab.activeBorderTop" = ui.blue;
    "tab.activeBorder" = ui.base;
    "tab.inactiveBackground" = ui.page;
    "tab.inactiveForeground" = ui.muted;
    "tab.hoverBackground" = ui.surface;
    "tab.border" = ui.rule;
    "tab.unfocusedActiveBorderTop" = ui.rule;

    "titleBar.activeBackground" = ui.page;
    "titleBar.activeForeground" = ui.subtext;
    "titleBar.inactiveBackground" = ui.page;
    "titleBar.border" = ui.rule;
    "activityBar.background" = ui.page;
    "activityBar.foreground" = ui.text;
    "activityBar.inactiveForeground" = ui.muted;
    "activityBar.activeBorder" = ui.blue;
    "activityBar.border" = ui.rule;
    "activityBarBadge.background" = ui.blue;
    "activityBarBadge.foreground" = ui.onFill;
    "sideBar.background" = ui.page;
    "sideBar.foreground" = ui.subtext;
    "sideBar.border" = ui.rule;
    "sideBarSectionHeader.background" = ui.page;
    "sideBarSectionHeader.foreground" = ui.subtext;
    "sideBarSectionHeader.border" = ui.rule;
    "sideBarTitle.foreground" = ui.subtext;
    "list.activeSelectionBackground" = ui.blue;
    "list.activeSelectionForeground" = ui.onFill;
    "list.inactiveSelectionBackground" = ui.raised;
    "list.inactiveSelectionForeground" = ui.text;
    "list.hoverBackground" = ui.surface;
    "list.focusOutline" = ui.blue;
    "list.highlightForeground" = ui.blueBright;
    "list.errorForeground" = ui.magentaBright;
    "list.warningForeground" = theme.ansi."3";
    "gitDecoration.modifiedResourceForeground" = ui.purpleBright;
    "gitDecoration.untrackedResourceForeground" = ui.cyanBright;
    "gitDecoration.addedResourceForeground" = theme.ansi."2";
    "gitDecoration.deletedResourceForeground" = ui.magentaBright;
    "gitDecoration.ignoredResourceForeground" = ui.muted;

    "statusBar.background" = ui.page;
    "statusBar.foreground" = ui.subtext;
    "statusBar.border" = ui.rule;
    "statusBar.noFolderBackground" = ui.page;
    "statusBar.debuggingBackground" = ui.purple;
    "statusBar.debuggingForeground" = ui.onFill;
    "statusBarItem.remoteBackground" = ui.blue;
    "statusBarItem.remoteForeground" = ui.onFill;
    "statusBarItem.hoverBackground" = ui.raised;

    "panel.background" = ui.base;
    "panel.border" = ui.rule;
    "panelTitle.activeBorder" = ui.blue;
    "panelTitle.activeForeground" = ui.text;
    "panelTitle.inactiveForeground" = ui.muted;

    "input.background" = ui.surface;
    "input.border" = ui.rule;
    "input.foreground" = ui.text;
    "input.placeholderForeground" = ui.muted;
    "inputOption.activeBorder" = ui.blue;
    "dropdown.background" = ui.surface;
    "dropdown.border" = ui.rule;
    "quickInput.background" = ui.surface;
    "quickInputList.focusBackground" = ui.blue;
    "quickInputList.focusForeground" = ui.onFill;
    "button.background" = ui.blue;
    "button.foreground" = ui.onFill;
    "button.hoverBackground" = ui.blueBright;
    "button.secondaryBackground" = ui.raised;
    "button.secondaryForeground" = ui.text;
    "badge.background" = ui.blue;
    "badge.foreground" = ui.onFill;
    "progressBar.background" = ui.blue;
    "scrollbar.shadow" = "#00000000";
    "scrollbarSlider.background" = "${ui.highlight}88";
    "scrollbarSlider.hoverBackground" = ui.highlight;
    "scrollbarSlider.activeBackground" = ui.rule;
    "notifications.background" = ui.surface;
    "notifications.border" = ui.rule;
    "notificationCenterHeader.background" = ui.raised;
    "menu.background" = ui.surface;
    "menu.border" = ui.rule;
    "menu.selectionBackground" = ui.blue;
    "menu.selectionForeground" = ui.onFill;
    "menu.separatorBackground" = ui.rule;
    "breadcrumb.foreground" = ui.muted;
    "breadcrumb.focusForeground" = ui.text;
    "peekView.border" = ui.blue;
    "peekViewEditor.background" = ui.page;
    "peekViewResult.background" = ui.surface;
    "peekViewTitle.background" = ui.surface;

    "terminal.background" = ui.base;
    "terminal.foreground" = theme.foreground;
    "terminalCursor.foreground" = ui.blueBright;
    "terminal.selectionBackground" = ui.highlight;
  }
  // lib.listToAttrs (
    lib.imap0
      (i: name: {
        name = "terminal.ansi${name}";
        value = theme.ansi.${toString i};
      })
      [
        "Black"
        "Red"
        "Green"
        "Yellow"
        "Blue"
        "Magenta"
        "Cyan"
        "White"
        "BrightBlack"
        "BrightRed"
        "BrightGreen"
        "BrightYellow"
        "BrightBlue"
        "BrightMagenta"
        "BrightCyan"
        "BrightWhite"
      ]
  );

  tokenRule = scope: foreground: extra: {
    inherit scope;
    settings = {
      inherit foreground;
    }
    // extra;
  };

  tokenColors = {
    textMateRules = [
      (tokenRule [ "comment" "punctuation.definition.comment" ] syntax.comment { fontStyle = "italic"; })
      (tokenRule [ "keyword" "storage.type" "storage.modifier" "keyword.control" ] syntax.keyword { })
      (tokenRule [ "entity.name.function" "support.function" "meta.function-call" ] syntax.function { })
      (tokenRule [
        "entity.name.type"
        "entity.name.class"
        "support.type"
        "support.class"
        "entity.other.inherited-class"
      ] syntax.type { })
      (tokenRule [ "string" "string.quoted" "string.template" ] syntax.string { })
      (tokenRule [
        "constant.numeric"
        "constant.language"
        "constant.character"
        "constant.other"
      ] syntax.number { })
      (tokenRule [
        "variable.other.property"
        "variable.other.object.property"
        "support.variable.property"
        "entity.name.tag"
        "entity.other.attribute-name"
      ] syntax.property { })
      (tokenRule [ "keyword.operator" "punctuation" "meta.brace" ] syntax.operator { })
      (tokenRule [ "variable" "variable.other" "variable.parameter" ] syntax.variable { })
      (tokenRule [ "invalid" ] ui.magentaBright { })
    ];
  };

  themePackages = lib.filter (pkg: pkg != null) (
    lib.attrsets.mapAttrsToList (_: theme: theme.vscodePkg or null) config.custom.themes
  );
in
{
  programs.vscode = {
    enable = true;
    profiles.default = {
      extensions =
        with pkgs.vscode-extensions;
        [
          arrterian.nix-env-selector
          # Tooling
          ms-azuretools.vscode-docker
          ms-vscode-remote.remote-containers
          bbenoist.nix
          jnoortheen.nix-ide

          # Javascript, TypeScript and CSS
          esbenp.prettier-vscode
          dbaeumer.vscode-eslint
          yoavbls.pretty-ts-errors
          unifiedjs.vscode-mdx
          styled-components.vscode-styled-components
          bradlc.vscode-tailwindcss
          svelte.svelte-vscode

          # Rust
          rust-lang.rust-analyzer
          tamasfe.even-better-toml

          # AI Assistance
          # anthropic.claude-code

          # QoL
          formulahendry.auto-close-tag
          formulahendry.auto-rename-tag

          # Icons
          pkief.material-icon-theme
        ]
        ++ themePackages;

      userSettings =
        let
          fontFamily = design.fonts.mono;
          fontSize = design.fonts.size;
        in
        foldl' recursiveUpdate
          {
            "workbench.iconTheme" = "material-icon-theme";
            "editor.fontFamily" = fontFamily;
            "editor.fontSize" = fontSize;
            "editor.lineHeight" = design.fonts.lineHeight;
            "editor.fontWeight" = "normal";
            "editor.fontLigatures" = true;
            "editor.wordWrap" = "on";
            "terminal.integrated.fontFamily" = fontFamily;
            "terminal.integrated.fontLigatures.enabled" = true;
            "terminal.integrated.fontSize" = fontSize;
            "terminal.integrated.lineHeight" = 0.9;
            "files.autoSave" = "afterDelay";
            "files.autoSaveDelay" = 500;
            "editor.formatOnSave" = true;
            "workbench.colorTheme" = theme.vscode;
            # Restyle only when running the Mikoto tokens over the base theme;
            # other themes ship complete VSCode themes of their own.
            "workbench.colorCustomizations" = lib.optionalAttrs (theme.vscodePkg == null) workbenchColors;
            "editor.tokenColorCustomizations" = lib.optionalAttrs (theme.vscodePkg == null) tokenColors;
            "editor.cursorBlinking" = "solid";
            "workbench.panel.defaultLocation" = "top";
            "workbench.editor.empty.hint" = "hidden";
            "terminal.integrated.initialHint" = false;
            "terminal.integrated.suggest.enabled" = false;
            "editor.inlayHints.enabled" = "offUnlessPressed";
          }
          [

            (listToAttrs (
              map
                (lang: {
                  name = "[${lang}]";
                  value = {
                    "editor.defaultFormatter" = "esbenp.prettier-vscode";
                    "editor.tabSize" = 2;
                  };
                })
                [
                  "javascript"
                  "javascriptreact"
                  "typescript"
                  "typescriptreact"
                  "html"
                  "css"
                  "svelte"
                  "json"
                  "jsonc"
                ]
            ))
          ];

      keybindings = [
        {
          key = "ctrl+c";
          command = "workbench.action.terminal.copySelection";
          when = "terminalFocus && terminalProcessSupported && terminalTextSelected";
        }
        {
          key = "ctrl+v";
          command = "workbench.action.terminal.paste";
          when = "terminalFocus && terminalProcessSupported";
        }
        {
          key = "shift+enter";
          command = "workbench.action.terminal.sendSequence";
          args.text = "\\\r\n";
          when = "terminalFocus";
        }
      ];
    };
  };

}
