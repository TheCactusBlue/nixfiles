{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui mode;
  design = config.custom.design;
  dark = mode == "dark";

  # libadwaita (GTK4) and adw-gtk3 (GTK3) share these named colours, so one
  # stylesheet puts Nautilus, pavucontrol, polkit dialogs etc. on Mikoto surfaces.
  adwaitaColors = ''
    @define-color accent_color ${ui.blueBright};
    @define-color accent_bg_color ${ui.blue};
    @define-color accent_fg_color ${ui.onFill};
    @define-color destructive_color ${ui.magentaBright};
    @define-color destructive_bg_color ${ui.magenta};
    @define-color destructive_fg_color ${ui.onFill};
    @define-color error_color ${ui.magentaBright};
    @define-color error_bg_color ${ui.magenta};
    @define-color error_fg_color ${ui.onFill};

    @define-color window_bg_color ${ui.base};
    @define-color window_fg_color ${ui.text};
    @define-color view_bg_color ${ui.page};
    @define-color view_fg_color ${ui.text};
    @define-color headerbar_bg_color ${ui.surface};
    @define-color headerbar_fg_color ${ui.text};
    @define-color headerbar_backdrop_color ${ui.base};
    @define-color headerbar_border_color ${ui.rule};
    @define-color sidebar_bg_color ${ui.surface};
    @define-color sidebar_fg_color ${ui.text};
    @define-color sidebar_backdrop_color ${ui.base};
    @define-color sidebar_border_color ${ui.rule};
    @define-color card_bg_color ${ui.surface};
    @define-color card_fg_color ${ui.text};
    @define-color dialog_bg_color ${ui.surface};
    @define-color dialog_fg_color ${ui.text};
    @define-color popover_bg_color ${ui.raised};
    @define-color popover_fg_color ${ui.text};
    @define-color thumbnail_bg_color ${ui.surface};
    @define-color thumbnail_fg_color ${ui.text};
  '';
in
{
  gtk = {
    enable = true;
    colorScheme = mode;

    theme = {
      package = pkgs.adw-gtk3;
      name = if dark then "adw-gtk3-dark" else "adw-gtk3";
    };

    iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };

    font = {
      name = design.fonts.ui;
      size = 11;
    };

    gtk3.extraCss = adwaitaColors;
    gtk4.extraCss = adwaitaColors;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    # Apps that follow the portal (Firefox, libadwaita) switch live with this
    color-scheme = if dark then "prefer-dark" else "prefer-light";
    accent-color = "blue";
    font-name = "${design.fonts.ui} 11";
    monospace-font-name = "${design.fonts.mono} 11";
  };
}
