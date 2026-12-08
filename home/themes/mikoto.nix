{ pkgs, ... }:
# Mikoto: near-black cells on 1px rules, electric accents.
# Source of truth for the palette in design-language.html; fills are tuned so
# their text clears WCAG AA (cyan takes dark text, purple/magenta step one
# shade deeper than the web palette so white text reads).
{
  # VSCode has no Mikoto extension; the base theme is restyled from `ui` and
  # `syntax` in home/pkgs/vscode. Zed gets a generated theme (zed = null).
  vscode = "Default Dark Modern";

  background = "#0d0d10";
  foreground = "#ececf1";

  ui = {
    page = "#0a0a0c";
    base = "#0d0d10";
    surface = "#141418";
    raised = "#1c1c22";
    highlight = "#26262e";
    rule = "#2a2a32";

    text = "#ececf1";
    subtext = "#9ca3af";
    muted = "#6b7280";

    blue = "#2563eb";
    blueBright = "#60a5fa";
    cyan = "#06b6d4";
    cyanBright = "#22d3ee";
    purple = "#7c3aed";
    purpleBright = "#a78bfa";
    magenta = "#db2777";
    magentaBright = "#f472b6";

    onFill = "#ffffff";
    onCyan = "#0a0a0c";
  };

  # Code stays mostly cool: blues and violets for structure, cyan for types,
  # the one warm-ish note (pink) reserved for literals.
  syntax = {
    comment = "#6b7280";
    keyword = "#a78bfa";
    function = "#60a5fa";
    type = "#22d3ee";
    string = "#6ee7b7";
    number = "#f9a8d4";
    property = "#93c5fd";
    operator = "#9ca3af";
    variable = "#ececf1";
  };

  ansi = {
    "0" = "#141418";
    "1" = "#f0527a";
    "2" = "#34d399";
    "3" = "#fbbf24";
    "4" = "#3b82f6";
    "5" = "#ec4899";
    "6" = "#06b6d4";
    "7" = "#9ca3af";
    "8" = "#6b7280";
    "9" = "#fb7194";
    "10" = "#6ee7b7";
    "11" = "#fcd34d";
    "12" = "#60a5fa";
    "13" = "#f472b6";
    "14" = "#22d3ee";
    "15" = "#ffffff";
  };
}
