# macOS settings: the ones changed from Apple's defaults.

{ username, ... }:
let
  # USB HID usage codes for the keys to swap.
  capsLock = 30064771129; # 0x700000039
  leftControl = 30064771296; # 0x7000000E0
in
{
  system.defaults = {
    dock = {
      autohide = true;
      # No pinned apps, and no Downloads stack.
      persistent-apps = [ ];
      persistent-others = [ ];
      tilesize = 48;
      # Minimizes with the "Scale" animation instead of "Genie".
      mineffect = "scale";
      # Minimizes windows into their app's icon.
      minimize-to-application = true;
      # Hides the dots under running apps.
      show-process-indicators = false;
      # Hides the recent apps section.
      show-recents = false;
      # Keeps Spaces in order instead of rearranging them by recent use.
      mru-spaces = false;
    };

    finder = {
      # Column view.
      FXPreferredViewStyle = "clmv";
      ShowPathbar = true;
      NewWindowTarget = "Documents";
      ShowExternalHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = false;
      # Deletes items in the Trash after 30 days.
      FXRemoveOldTrashItems = true;
    };

    WindowManager = {
      # Hides desktop items while Stage Manager is on.
      HideDesktop = true;
      # Clicking the wallpaper doesn't reveal the desktop.
      EnableStandardClickToShowDesktop = false;
      # No gaps around tiled windows.
      EnableTiledWindowMargins = false;
    };

    NSGlobalDomain = {
      # Switches between light and dark mode with the time of day.
      AppleInterfaceStyleSwitchesAutomatically = true;
      AppleICUForce24HourTime = true;
      # Tab moves through every control, not just text fields and lists.
      AppleKeyboardUIMode = 2;
      # Clicking in a scroll bar jumps to that spot.
      AppleScrollerPagingBehavior = true;
      # Fast key repeat, and a short delay before it starts.
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticInlinePredictionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      # Trackpad tracking speed.
      "com.apple.trackpad.scaling" = 2.0;
    };

    ".GlobalPreferences" = {
      # Mouse tracking speed.
      "com.apple.mouse.scaling" = 2.0;
      "com.apple.sound.beep.sound" = "/System/Library/Sounds/Morse.aiff";
    };

    trackpad = {
      # Tap to click.
      Clicking = true;
      TrackpadThreeFingerDrag = true;
      # Three-finger drag takes over three-finger swipes, so swipes between
      # Spaces and full-screen apps, and up for Mission Control, use four
      # fingers.
      TrackpadThreeFingerHorizSwipeGesture = 0;
      TrackpadThreeFingerVertSwipeGesture = 0;
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
    };

    menuExtraClock.ShowSeconds = true;

    # Settings nix-darwin has no option for.
    CustomUserPreferences.NSGlobalDomain = {
      # Turns off spelling correction in web views too.
      WebAutomaticSpellingCorrectionEnabled = false;
      # Trackpad scrolling speed.
      "com.apple.trackpad.scrolling" = 0.3125;
    };
  };

  # Tap to click also needs this, in the settings macOS keeps per Mac
  # ("currentHost"). nix-darwin can't write those, but Home Manager can.
  home-manager.users.${username}.targets.darwin.currentHostDefaults.NSGlobalDomain."com.apple.mouse.tapBehavior" = 1;

  # Makes macOS reload the settings above, so changes like tap to click take
  # effect without logging out.
  system.activationScripts.postActivation.text = ''
    launchctl asuser "$(id -u -- ${username})" sudo --user=${username} -- \
      /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';

  # Swaps Caps Lock and Control on every keyboard. This runs at each login,
  # because macOS forgets key remapping set this way when it restarts.
  launchd.user.agents.swap-caps-lock-and-control.serviceConfig = {
    ProgramArguments = [
      "/usr/bin/hidutil"
      "property"
      "--set"
      (builtins.toJSON {
        UserKeyMapping = [
          {
            HIDKeyboardModifierMappingSrc = capsLock;
            HIDKeyboardModifierMappingDst = leftControl;
          }
          {
            HIDKeyboardModifierMappingSrc = leftControl;
            HIDKeyboardModifierMappingDst = capsLock;
          }
        ];
      })
    ];
    RunAtLoad = true;
  };
}
