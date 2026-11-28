# Helper functions for `default.nix`.

let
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
in
{
  # Converts a space from `spaces` into the format of the Zen module's
  # `containers` option.
  mkContainer = space: {
    id = space.containerId;
    inherit (space) color;
    icon = "circle";
  };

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

  # Builds the path to Zen's default profile folder from the home-manager
  # config.
  mkZenProfilePath =
    config:
    "${config.programs.zen-browser.profilesPath}/${config.programs.zen-browser.profiles.default.path}";
}
