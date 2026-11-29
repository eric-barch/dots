# Zen configuration helper functions.

let
  # Each space gets tied to one Google account through its tab container. Gmail
  # and Google Calendar in the `blog` space should open the inbox and calendar
  # for eric@barch.blog, but for eric.michael.barch@gmail.com in the 
  # `professional` space.
  #
  # This function builds a URL that opens Google's account chooser with
  # `email` prefilled so you don't have to remember which space to sign into 
  # on the first open. It then continues to `continue` (Gmail or Calendar),
  # depending on the pin.
  mkGoogleUrl =
    email: continue: "https://accounts.google.com/AccountChooser?Email=${email}&continue=${continue}";

  # Zen saves the state for each space and pin under a UUID. This function
  # derives the UUID from a seed (e.g. `zen-space-blog`) so it stays consistent
  # across rebuilds. If it changed on rebuild (e.g. if we used a random UUID),
  # the following would happen:
  #
  #   - Spaces: Zen would replace the old space with a new empty one, and
  #             since `spacesForce = true` in `default.nix`, `home-manager` 
  #             would delete the old one and its state would be lost.
  #   - Pins: Each pin would reset, dropping any state tied to it (e.g. the
  #           tab it had open).
  mkUuid =
    seed:
    let
      h = builtins.hashString "sha256" seed;
      s = builtins.substring;
    in
    "${s 0 8 h}-${s 8 4 h}-4${s 13 3 h}-8${s 17 3 h}-${s 20 12 h}";
in
{
  # Converts a space from the format of the `spaces` attribute set in
  # `default.nix` into the format of the Zen module's `containers` option.
  mkContainer = space: {
    id = space.containerId;
    inherit (space) color;
    icon = "circle";
  };

  # Builds Zen's `ExtensionSettings` policy from a list of extensions from
  # addons.mozilla.org, each with its `id` and `slug`.
  #
  # Each extension installs automatically, always at its latest version, with
  # its icon in the extensions menu instead of the toolbar.
  mkExtensionSettings =
    extensions:
    builtins.listToAttrs (
      map (extension: {
        name = extension.id;
        value = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${extension.slug}/latest.xpi";
          installation_mode = "normal_installed";
          default_area = "menupanel";
        };
      }) extensions
    );

  # Converts a space from the format of the `spaces` attribute set in 
  # `default.nix` into the format of the Zen module's `spaces` option, with 
  # Gmail and Google Calendar pinned as Essentials.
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
