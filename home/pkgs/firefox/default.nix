{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (config.custom.design) fonts;

  # The page carries the current theme and its counterpart, picked by
  # prefers-color-scheme (which follows the gtk color-scheme the theme sets).
  # Ordering by mode rather than current/counterpart makes both
  # specialisations render the identical page, so the store path is stable
  # and theme-toggle restyles it live without restarting Firefox.
  themes = lib.filter (t: t != null) [
    config.custom.themes.${config.custom.currentTheme}
    (lib.mapNullable (
      n: config.custom.themes.${n}
    ) config.custom.themes.${config.custom.currentTheme}.counterpart)
  ];
  dark = lib.findFirst (t: t.mode == "dark") null themes;
  light = lib.findFirst (t: t.mode == "light") null themes;

  palette = theme: ''
    --page: ${theme.ui.page};
    --surface: ${theme.ui.surface};
    --raised: ${theme.ui.raised};
    --highlight: ${theme.ui.highlight};
    --rule: ${theme.ui.rule};
    --text: ${theme.ui.text};
    --subtext: ${theme.ui.subtext};
    --muted: ${theme.ui.muted};
    --accent: ${theme.ui.blue};
    --accent-bright: ${theme.ui.blueBright};
    --heading: ${theme.ui.purpleBright};
    --radius: ${toString (theme.design.radius or 0)}px;
  '';

  # A single-mode theme is used unconditionally; a pair switches by media query.
  paletteCss =
    if dark != null && light != null then
      ''
        :root { color-scheme: light; ${palette light} }
        @media (prefers-color-scheme: dark) {
          :root { color-scheme: dark; ${palette dark} }
        }
      ''
    else
      ":root { color-scheme: ${(lib.head themes).mode}; ${palette (lib.head themes)} }";

  # Firefox resolves symlinks for file:// URLs, and only blanks the URL bar
  # when the loaded URL equals the new tab URL exactly, so point straight at
  # the store file rather than a symlink in $HOME.
  startpage = pkgs.writeText "startpage.html" html;
  startpageUrl = "file://${startpage}";

  # Edit these to change what's on the page. Each group is a column.
  links = [
    {
      name = "daily";
      items = [
        {
          label = "YouTube";
          url = "https://www.youtube.com/";
        }
        {
          label = "Hacker News";
          url = "https://news.ycombinator.com/";
        }
        {
          label = "Gmail";
          url = "https://mail.google.com/";
        }
        {
          label = "Claude";
          url = "https://claude.ai/";
        }
      ];
    }
    {
      name = "dev";
      items = [
        {
          label = "GitHub";
          url = "https://github.com/";
        }
        {
          label = "mikotoIO/mikoto";
          url = "https://github.com/mikotoIO/mikoto";
        }
        {
          label = "Claude Console";
          url = "https://platform.claude.com/";
        }
      ];
    }
    {
      name = "nix";
      items = [
        {
          label = "Packages";
          url = "https://search.nixos.org/packages?channel=unstable";
        }
        {
          label = "NixOS options";
          url = "https://search.nixos.org/options?channel=unstable";
        }
        {
          label = "Home Manager options";
          url = "https://home-manager-options.extranix.com/?release=master";
        }
        {
          label = "Noogle";
          url = "https://noogle.dev/";
        }
        {
          label = "niri wiki";
          url = "https://github.com/YaLTeR/niri/wiki";
        }
      ];
    }
  ];

  esc = lib.escapeXML;

  renderGroup = group: ''
    <section>
      <h2>${esc group.name}</h2>
      <ul>
        ${lib.concatMapStrings (
          item: ''<li><a href="${esc item.url}">${esc item.label}</a></li>''
        ) group.items}
      </ul>
    </section>
  '';

  html = ''
    <!doctype html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="color-scheme" content="light dark">
      <title>New Tab</title>
      <style>
        ${paletteCss}
        * { box-sizing: border-box; margin: 0; padding: 0; }
        html, body { height: 100%; }
        body {
          background: var(--page);
          color: var(--text);
          font: 15px/1.5 "${fonts.ui}", sans-serif;
          display: grid;
          place-items: center;
          padding: 16px;
        }
        main { width: min(720px, 100%); display: grid; gap: 40px; }
        header { display: flex; align-items: baseline; gap: 20px; flex-wrap: wrap; }
        #clock {
          font: 300 64px/1 "${fonts.display}", "${fonts.ui}", sans-serif;
          letter-spacing: 0.02em;
          font-variant-numeric: tabular-nums;
        }
        #date { color: var(--subtext); font-size: 17px; }
        form { position: relative; }
        input {
          width: 100%;
          padding: 14px 18px;
          font: inherit;
          font-size: 17px;
          color: var(--text);
          background: var(--surface);
          border: 1px solid var(--rule);
          border-radius: var(--radius);
          outline: none;
        }
        input::placeholder { color: var(--muted); }
        input:focus { border-color: var(--accent); background: var(--raised); }
        .groups {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
          gap: 28px;
        }
        h2 {
          font-size: 12px;
          font-weight: 500;
          text-transform: uppercase;
          letter-spacing: 0.12em;
          color: var(--heading);
          margin-bottom: 8px;
        }
        ul { list-style: none; display: grid; gap: 2px; }
        a {
          display: block;
          padding: 4px 10px;
          margin-left: -10px;
          color: var(--subtext);
          text-decoration: none;
          border-radius: calc(var(--radius) / 2);
        }
        a:hover, a:focus-visible {
          color: var(--accent-bright);
          background: var(--highlight);
          outline: none;
        }
      </style>
    </head>
    <body>
      <main>
        <header>
          <div id="clock"></div>
          <div id="date"></div>
        </header>
        <form id="search" action="https://www.google.com/search" method="get" autocomplete="off">
          <input name="q" id="q" placeholder="Search or enter address" autofocus>
        </form>
        <div class="groups">
          ${lib.concatMapStrings renderGroup links}
        </div>
      </main>
      <script>
        const clock = document.getElementById("clock");
        const date = document.getElementById("date");
        function tick() {
          const now = new Date();
          clock.textContent = now.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit", hour12: false });
          date.textContent = now.toLocaleDateString([], { weekday: "long", month: "long", day: "numeric" });
        }
        tick();
        setInterval(tick, 1000);

        // Something that looks like an address is opened directly instead of searched.
        const q = document.getElementById("q");
        document.getElementById("search").addEventListener("submit", (e) => {
          const v = q.value.trim();
          if (/^[a-z][a-z0-9+.-]*:\/\//i.test(v)) {
            e.preventDefault();
            location.href = v;
          } else if (/^[^\s/]+\.[a-z]{2,}(\/\S*)?$/i.test(v) || /^localhost(:\d+)?(\/\S*)?$/.test(v)) {
            e.preventDefault();
            location.href = (v.startsWith("localhost") ? "http://" : "https://") + v;
          }
        });

        // Typing anywhere goes to the search box; "/" focuses it explicitly.
        document.addEventListener("keydown", (e) => {
          if (document.activeElement === q || e.ctrlKey || e.metaKey || e.altKey) return;
          if (e.key === "/") { e.preventDefault(); q.focus(); }
          else if (e.key.length === 1) q.focus();
        });
        q.focus();
      </script>
    </body>
    </html>
  '';
in
{
  programs.firefox = {
    enable = true;

    # New tab URL can only be overridden from privileged code, so it goes
    # through autoconfig (mozilla.cfg) rather than a pref or policy.
    package = pkgs.firefox.override {
      extraAutoConfig = ''
        pref("general.config.sandbox_enabled", false);
      '';
      extraPrefs = ''
        try {
          ChromeUtils.importESModule("resource:///modules/AboutNewTab.sys.mjs")
            .AboutNewTab.newTabURL = "${startpageUrl}";
        } catch (e) {
          Components.utils.reportError(e);
        }
      '';
    };

    policies = {
      Homepage.URL = startpageUrl;
      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredStories = false;
        Stories = false;
        Locked = false;
      };
    };
  };

  programs.chromium = {
    enable = true;
  };
}
