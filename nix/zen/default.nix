# Zen configuration.

{ inputs, config, lib, pkgs, ... }:
let
  inherit (import ./lib.nix) mkContainer mkExtensionSettings mkSpace mkZenProfilePath;

  # The extensions to install, each with its ID and the slug of its
  # addons.mozilla.org page. Both are required by Zen's `ExtensionSettings`
  # policy. Zen identifies an installed extension by its ID, which the
  # addon developer sets in the extension itself and which never changes. The 
  # slug is only the name in the extension's addons.mozilla.org URL, and is 
  # used to download it.
  extensions = [
    {
      id = "{d634138d-c276-4fc8-924b-40a0ea21d284}";
      slug = "1password-x-password-manager";
    }
    {
      id = "addon@darkreader.org";
      slug = "darkreader";
    }
    {
      id = "uBlock0@raymondhill.net";
      slug = "ublock-origin";
    }
    {
      id = "{d7742d87-e61d-4b78-b8a1-b469842139fa}";
      slug = "vimium-ff";
    }
  ];

  # Each space's configuration.
  # [Containers](https://support.mozilla.org/en-US/kb/how-use-firefox-containers),
  # keyed by `containerId`, isolate cookies, so one browsing context can be 
  # used for work, another for social, etc.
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

  # Customizations to Zen's toolbar (the horizontal bar above the page, not the
  # vertical sidebar to the left of it).
  toolbarLayout = {
    # Format version of this layout. Without this, Firefox could try to migrate
    # the layout, adding or removing toolbar buttons.
    currentVersion = 28;
    # Buttons in each toolbar area, in order. Areas not listed here keep Zen's
    # defaults.
    placements = {
      # Removes the compact mode toggle from the top of the sidebar. Compact
      # mode should instead be toggled with its keyboard shortcut.
      zen-sidebar-top-buttons = [ ];
      # `userChrome.css` moves `back-button`, `forward-button`, and
      # `stop-reload-button` to the top of the sidebar, since Zen can't place
      # them there natively.
      nav-bar = [
        "back-button"
        "forward-button"
        "stop-reload-button"
        "urlbar-container"
        "unified-extensions-button"
      ];
    };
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
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  # HACK: Dark Reader can't be configured by policy, and only reads settings it
  # saved itself. On a new profile, this saves one for it first, so it follows
  # the system's light or dark mode. It depends on Firefox's sync storage
  # format and Dark Reader's settings format, so either changing would quietly
  # undo it.
  home.activation.zenSeedDarkReader =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.bash}/bin/bash ${./seed-dark-reader.bash} ${lib.escapeShellArg (mkZenProfilePath config)} ${lib.getExe' pkgs.sqlite "sqlite3"}
    '';

  # HACK: The Zen flake skips writing spaces and pins when the profile has no
  # session file yet, e.g. on a new profile or after wiping Zen state. This
  # creates an empty one first, before the flake's `zen-browser-default` step.
  # TODO: Check periodically whether the Zen flake has fixed this, and remove 
  # this step and `seed-session.bash` if it has. The skip is in
  # `hm-module/session/store.nix` in
  # https://github.com/0xc000022070/zen-browser-flake.
  home.activation.zenSeedSession =
    lib.hm.dag.entryBetween [ "zen-browser-default" ] [ "writeBoundary" ] ''
      run ${pkgs.bash}/bin/bash ${./seed-session.bash} ${lib.escapeShellArg (mkZenProfilePath config)} ${lib.getExe pkgs.mozlz4a}
    '';

  # Overrides keyboard shortcuts, keyed by <key> id. Makes ⌘/ toggle compact
  # mode instead of Zen's default ⌘S.
  home.file."${mkZenProfilePath config}/customKeys.json".text = builtins.toJSON {
    zen-compact-mode-toggle = {
      modifiers = "accel";
      key = "/";
    };
  };

  # HACK: home-manager links `profiles.ini` from the read-only Nix store. Zen
  # tries to record which profile it uses there, and when it can't, it opens a
  # new empty profile instead of the one this config sets up.
  # `MOZ_LEGACY_PROFILES=1` makes Zen skip that and open the default profile.
  # On macOS, home-manager's docs say to set it with `launchctl setenv` so apps
  # opened from the Dock see it too.
  # TODO: Remove this once the Zen flake installs `profiles.ini` as a writable
  # file, as proposed in
  # https://github.com/0xc000022070/zen-browser-flake/pull/401.
  launchd.agents.moz-legacy-profiles = {
    enable = true;
    config = {
      ProgramArguments = [ "/bin/launchctl" "setenv" "MOZ_LEGACY_PROFILES" "1" ];
      RunAtLoad = true;
    };
  };

  programs.zen-browser = {
    darwinDefaultsId = "app.zen-browser.zen";
    enable = true;
    policies = {
      DisableFirefoxAccounts = true;
      ExtensionSettings = mkExtensionSettings extensions;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
      "3rdparty".Extensions."uBlock0@raymondhill.net".toOverwrite.filters = uBlockFilters;
    };
    profiles.default = {
      containers = builtins.mapAttrs (_: mkContainer) spaces;
      containersForce = true;
      search = {
        force = true;
        default = "ddg";
      };
      settings = {
        # Skips the warning page when opening about:config.
        "browser.aboutConfig.showWarning" = false;
        # Stops Zen from asking to be the default browser.
        "browser.shell.checkDefaultBrowser" = false;
        # Applies the toolbar layout from `toolbarLayout`.
        "browser.uiCustomization.state" = builtins.toJSON toolbarLayout;
        # Quits on ⌘Q right away, without asking to confirm.
        "browser.warnOnQuitShortcut" = false;
        # 1Password handles addresses and cards.
        "extensions.formautofill.addresses.capture.enabled" = false;
        "extensions.formautofill.creditCards.enabled" = false;
        # Don't open Zen's privacy policy as a first-run tab.
        "startup.homepage_welcome_url.additional" = "";
        # HACK: Zen adds a compact mode toggle on first run regardless of the
        # layout, ignoring its removal in `toolbarLayout`. Marking this done 
        # keeps it out.
        "zen.ui.migration.compact-mode-button-added" = true;
        # Makes compact mode hide the address bar too, not just the sidebar.
        "zen.view.compact.hide-toolbar" = true;
        # Moves the page down when the hidden toolbar appears, instead of
        # covering the top of the page.
        "zen.view.shift-down-site-on-hover" = true;
        # Moves the new tab button to the bottom of the tab stack. This is more
        # intuitive because it's where the new tab appears.
        "zen.view.show-newtab-button-top" = false;
        # Moves the address bar to its own toolbar above the page, rather than
        # at the top of the left sidebar.
        "zen.view.use-single-toolbar" = false;
        # Don't open Zen's welcome screen as a first-run tab.
        "zen.welcome-screen.seen" = true;
        # New windows share only pinned tabs and Essentials, not every tab.
        "zen.window-sync.sync-only-pinned-tabs" = true;
        # Gives each space its own Essentials, based on its container.
        "zen.workspaces.container-specific-essentials-enabled" = true;
      };
      spaces = builtins.mapAttrs mkSpace spaces;
      spacesForce = true;
      # `userChrome.css` moves `back-button`, `forward-button`, and
      # `stop-reload-button` to the top of the sidebar, since Zen can't place
      # them there natively.
      userChrome = builtins.readFile ./userChrome.css;
    };
  };
}
