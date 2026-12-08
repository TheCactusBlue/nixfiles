{ lib, ... }:

with lib;
{
  options.desktop.niri.outputs = mkOption {
    type = types.attrsOf (
      types.submodule {
        options = {
          mode = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = ''
              `<width>x<height>` or `<width>x<height>@<refresh>`. A refresh rate
              must match `niri msg outputs` exactly (to three decimals); without
              one niri picks the highest rate for the resolution.
            '';
          };
          scale = mkOption {
            type = types.nullOr types.number;
            default = null;
          };
          position = mkOption {
            type = types.nullOr (
              types.submodule {
                options = {
                  x = mkOption { type = types.int; };
                  y = mkOption { type = types.int; };
                };
              }
            );
            default = null;
            description = "Top-left corner in logical (scaled) pixels";
          };
          transform = mkOption {
            type = types.nullOr (
              types.enum [
                "normal"
                "90"
                "180"
                "270"
                "flipped"
                "flipped-90"
                "flipped-180"
                "flipped-270"
              ]
            );
            default = null;
            description = "Counter-clockwise rotation";
          };
          extraConfig = mkOption {
            type = types.lines;
            default = "";
            description = "Raw KDL appended inside the output block, e.g. a `layout { }` override";
          };
        };
      }
    );
    description = ''
      Monitor configs for niri, keyed by connector name (`DP-2`) or by
      "<make> <model> <serial>" as printed by `niri msg outputs`. Rendered into
      `output` blocks of the niri config; see
      <https://niri-wm.github.io/niri/Configuration:-Outputs>.
    '';
    default = { };
    example = {
      "DP-5" = {
        mode = "3840x2160@60.000";
        scale = 1;
        position = {
          x = 0;
          y = 0;
        };
      };
    };
  };
}
