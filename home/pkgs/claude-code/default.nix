{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (config.custom.themes.${config.custom.currentTheme}) ui;

  # "#2563eb" -> "37;99;235" for truecolor escape sequences
  hexToRgb =
    hex:
    lib.concatMapStringsSep ";"
      (i: toString (lib.fromHexString (builtins.substring i 2 (lib.removePrefix "#" hex))))
      [
        0
        2
        4
      ];

  statusline = builtins.replaceStrings (map (k: "@${k}@") (lib.attrNames ui)) (map hexToRgb (
    lib.attrValues ui
  )) (builtins.readFile ./statusline.sh);

  allowedDomains = [
    # Repositories
    "github.com"
    "raw.githubusercontent.com"
    # Rust
    "docs.rs"
    "crates.io"
    "*.crates.io"
    # JS
    "npmjs.com"
    # Python
    "pypi.org"
    # AI
    "anthropic.com"
    "*.anthropic.com"
    "openai.com"
  ];
in
{
  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
    settings = {
      voiceEnabled = true;
      skipAutoPermissionPrompt = true;
      remoteControlAtStartup = false;
      idleCompaction = false;
      autoMemoryEnabled = false;
      extraKnownMarketplaces.claude-plugins-official.source = {
        source = "github";
        repo = "anthropics/claude-plugins-official";
      };
      enabledPlugins = {
        "frontend-design@claude-plugins-official" = true;
      };
      permissions.defaultMode = "auto";
      permissions.allow = [
        "Skill(*)"
        "WebSearch"
        "Read(~/.cargo/**)"
      ]
      ++ map (cmd: "Bash(${cmd})") [
        "find:*"
        "rg:*"
        "echo:*"
        "grep:*"
        "ls:*"
        "cat:*"
        "sed:*"
        "source:*"
        "tree:*"
        "tail:*"

        "gh pr list:*"
        "gh pr view:*"
        "gh pr diff:*"
        "gh api user:*"
        "gh repo view:*"
        "gh issue view:*"
        "git branch --show-current:*"
        "git diff:*"
        "git status:*"
        "git rev-parse:*"
        "git push:*"
        "git log:*"
      ]
      ++ map (site: "WebFetch(domain:${site})") allowedDomains;

      statusLine = {
        command = statusline;
        padding = 0;
        type = "command";
      };

      env = {
        CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1";
        CLAUDE_CODE_NO_FLICKER = "1";
        # Don't attach to the editor (Zed/VSCode terminals auto-connect otherwise),
        # which is what injects the "⧉ In <file>" open-file/selection context.
        CLAUDE_CODE_AUTO_CONNECT_IDE = "false";
      };

      spinnerVerbs = {
        mode = "append";
        verbs = [
          "Brainrotting"
          "Caffeinating"
          "Illuminating"
          "Herding"
          "Estrogenizing"
          "Force Feminizing"
          "Clairing"
          "Engineering"
          "Mutating"
          "Hyperstitioning"
          "Shipping"
          "Constructing"
          "Warping"
          "Magnetizing"
          "Watering"
          "Annihilating"
          "Aura Farming"
          "Procrastinating"
          "Imbuing"
        ];
      };
    };
    mcpServers = {
      playwright = {
        type = "stdio";
        # nixpkgs' wrapper pins PLAYWRIGHT_BROWSERS_PATH to Nix-built browsers.
        command = lib.getExe pkgs.playwright-mcp;
        # Headless so it never spawns windows that disturb the tiling layout.
        args = [ "--headless" ];
        env = { };
      };
    };

  };
  home.packages =
    with pkgs;
    [
      ripgrep
      sox
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      xclip
      wl-clipboard
    ];
}
