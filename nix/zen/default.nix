{ inputs, config, lib, pkgs, ... }:
let
  # Zen identifies each space and pin by a UUID and saves its state under that
  # UUID. This function derives the UUID from a seed (e.g. `zen-space-blog`)
  # so it stays the same across rebuilds. If it changed on rebuild (e.g. if we
  # used a random UUID), the following would happen:
  #
  #   - Spaces: Zen would replace the old space with a new empty one, and
  #             since `spacesForce = true`, `home-manager` would delete the
  #             old one and its state would be lost.
  #   - Pins: Each pin would reset, dropping any state tied to it, like the
  #           tab it had open.
  mkUuid =
    seed:
    let
      h = builtins.hashString "sha256" seed;
      s = builtins.substring;
    in
    "${s 0 8 h}-${s 8 4 h}-4${s 13 3 h}-8${s 17 3 h}-${s 20 12 h}";

  # Each space gets tied to one Google account through its tab container. Gmail
  # and Google Calendar in the `blog` space should open the inbox and calendar
  # for eric@barch.blog, but in the `professional` space they should open the 
  # inbox and calendar for eric.michael.barch@gmail.com.
  #
  # This function builds a URL that opens Google's account chooser with
  # `email` prefilled so you don't have to remember which space to sign into 
  # on the first open. It then continues to `continue`, Gmail or Calendar, 
  # depending on the pin.
  mkGoogleUrl =
    email: continue: "https://accounts.google.com/AccountChooser?Email=${email}&continue=${continue}";

  # Builds the `ExtensionSettings` policy entry for one extension from
  # addons.mozilla.org, given its slug (the name in its URL, e.g.
  # `ublock-origin`).
  #
  # The extension installs automatically, always at its latest version, with
  # its icon in the extensions menu instead of the toolbar. It can be disabled
  # in the Zen GUI, but must be removed from this config to fully uninstall it.
  mkExtensionSettings = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "normal_installed";
    default_area = "menupanel";
  };

  # Custom uBlock Origin filters, one per line in `ublock-filters.txt`. YouTube
  # put eric@barch.blog in an experiment that moves comments into a side panel
  # next to the video. These filters undo it, keeping comments below the video.
  # Source: https://techdows.com/how-to-revert-youtube-right-side-comment-desktop-layout.html
  #
  # uBlock replaces its "My filters" list with these on every start, so edits
  # made in the browser dashboard are lost. Instead, edit filters in
  # `ublock-filters.txt`, then run `home-manager switch` and restart Zen.
  uBlockFilters = lib.filter (l: l != "") (
    lib.splitString "\n" (builtins.readFile ./ublock-filters.txt)
  );

  # The configuration of each space.
  # [Containers](https://support.mozilla.org/en-US/kb/how-use-firefox-containers),
  # keyed by `containerId`, isolate cookies, so I can use one browsing context 
  # for work and another for social, for example.
  spaces = {
    blog = {
      position = 1;
      containerId = 1;
      color = "orange";
      icon = "🪵";
      email = "eric@barch.blog";
    };
    professional = {
      position = 2;
      containerId = 2;
      color = "green";
      icon = "👔";
      email = "eric.michael.barch@gmail.com";
    };
  };

  # Converts a space from `spaces` into the format of the Zen module's
  # `containers` option.
  mkContainer = space: {
    id = space.containerId;
    inherit (space) color;
    icon = "circle";
  };

  # Converts a space from `spaces` into the format of the Zen module's `spaces`
  # option, with Gmail and Google Calendar pinned as Essentials.
  mkSpace = name: space: {
    id = mkUuid "zen-space-${name}";
    inherit (space) position icon;
    container = space.containerId;
    pins = {
      gmail = {
        id = mkUuid "zen-pin-${name}-gmail";
        url = mkGoogleUrl space.email "https://mail.google.com/mail/";
        position = 1;
        isEssential = true;
        container = space.containerId;
      };
      googleCalendar = {
        id = mkUuid "zen-pin-${name}-calendar";
        url = mkGoogleUrl space.email "https://calendar.google.com/calendar/";
        position = 2;
        isEssential = true;
        container = space.containerId;
      };
    };
  };

  # Customizations to Zen's default toolbar layout.
  toolbarLayout = {
    # Format version of this layout. Without it, Firefox may try to migrate
    # the layout, adding or removing toolbar buttons.
    currentVersion = 28;
    # Buttons in each toolbar area, in order. Areas not listed here keep Zen's
    # defaults.
    placements = {
      # Removes the compact mode toggle from the top of the sidebar. Compact
      # mode should be toggled with its keyboard shortcut instead.
      zen-sidebar-top-buttons = [ ];
      # The toolbar above the page. `userChrome.css` moves `back-button`,
      # `forward-button`, and `stop-reload-button` to the top of the sidebar,
      # since Zen can't place them there natively.
      nav-bar = [
        "back-button"
        "forward-button"
        "stop-reload-button"
        "urlbar-container"
        "unified-extensions-button"
      ];
    };
  };

  # HACK: the flake skips writing spaces and pins when Zen's session file
  # doesn't exist yet (a new profile), so seed an empty one.
  # TODO: remove once upstream fixes it:
  # https://github.com/0xc000022070/zen-browser-flake/pull/401
  zenProfilePath =
    "${config.programs.zen-browser.profilesPath}/${config.programs.zen-browser.profiles.default.path}";
  emptySession = pkgs.writeText "zen-empty-session.json" (
    builtins.toJSON {
      lastCollected = 0;
      spaces = [ ];
      tabs = [ ];
      folders = [ ];
      groups = [ ];
      splitViewData = [ ];
    }
  );
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;
    darwinDefaultsId = "app.zen-browser.zen";

    policies = {
      # Skip Zen's first-run and post-update tabs.
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
      # No Mozilla account sign-in or sync.
      DisableFirefoxAccounts = true;

      ExtensionSettings = {
        "{d634138d-c276-4fc8-924b-40a0ea21d284}" = mkExtensionSettings "1password-x-password-manager";
        "addon@darkreader.org" = mkExtensionSettings "darkreader";
        "uBlock0@raymondhill.net" = mkExtensionSettings "ublock-origin";
        "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = mkExtensionSettings "vimium-ff";
      };

      # Settings handed to extensions; see uBlockFilters.
      "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite.filters = uBlockFilters;
    };

    # See HACK note above.
    activationFragments.default = [
      {
        priority = 0;
        requiresLock = true;
        skipSubject = "initial session";
        text = ''
          if [[ ! -e ${lib.escapeShellArg "${zenProfilePath}/zen-sessions.jsonlz4"} ]]; then
            run mkdir -p ${lib.escapeShellArg zenProfilePath}
            run ${lib.getExe pkgs.mozlz4a} ${emptySession} \
              ${lib.escapeShellArg "${zenProfilePath}/zen-sessions.jsonlz4"}
          fi
        '';
      }
    ];

    profiles.default = {
      id = 0;
      path = "default";
      isDefault = true;

      settings = {
        "browser.warnOnQuitShortcut" = false;
        "browser.shell.checkDefaultBrowser" = false;
        "browser.aboutConfig.showWarning" = false;
        "zen.workspaces.container-specific-essentials-enabled" = true;
        "zen.view.show-newtab-button-top" = false;
        # Address bar in its own toolbar above the page, not in the sidebar.
        "zen.view.use-single-toolbar" = false;
        # New windows share only pinned tabs and Essentials, not every tab.
        "zen.window-sync.sync-only-pinned-tabs" = true;
        "browser.uiCustomization.state" = builtins.toJSON toolbarLayout;
        # Zen adds a compact mode toggle on first run regardless of the
        # layout; marking that done keeps it out.
        "zen.ui.migration.compact-mode-button-added" = true;
        "zen.welcome-screen.seen" = true;
        # Zen opens its privacy policy as a second first-run tab.
        "startup.homepage_welcome_url.additional" = "";
        # 1Password handles addresses and cards.
        "extensions.formautofill.addresses.capture.enabled" = false;
        "extensions.formautofill.creditCards.enabled" = false;
        # Compact mode hides the sidebar and the address bar together.
        "zen.view.compact.hide-tabbar" = true;
        "zen.view.compact.hide-toolbar" = true;
      };

      userChrome = builtins.readFile ./userChrome.css;

      search = {
        force = true;
        default = "ddg";
      };

      containersForce = true;
      containers = lib.mapAttrs (_: mkContainer) spaces;

      spacesForce = true;
      spaces = lib.mapAttrs mkSpace spaces;
    };
  };

  # Keyboard shortcut overrides, by <key> id; an empty entry turns one off.
  # Compact mode toggles with ⌃/ instead of Zen's default ⌘S. Read-only, so
  # changes made in about:keyboard won't stick.
  home.file."${zenProfilePath}/customKeys.json".text = builtins.toJSON {
    zen-compact-mode-toggle = {
      modifiers = "control";
      key = "/";
    };
  };

  # home-manager owns profiles.ini, so Zen can't save its profile choice;
  # this makes it use the Default=1 profile.
  launchd.agents.moz-legacy-profiles = {
    enable = true;
    config = {
      ProgramArguments = [ "/bin/launchctl" "setenv" "MOZ_LEGACY_PROFILES" "1" ];
      RunAtLoad = true;
    };
  };
}
