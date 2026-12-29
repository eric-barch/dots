# Rex configuration.

{ lib, pkgs, ... }:
{
  # Installs Rex if it's missing. Rex is a closed beta with no Nix package or
  # Homebrew cask, and it ships several builds a day and updates itself, so
  # pinning a version here would always be stale. Instead this installs the
  # latest build once and leaves updates to Rex.
  # TODO: Once Rex has stable releases or a public flake, package it properly
  # and remove this step and `install-rex.bash`.
  home.activation.rexInstall =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.bash}/bin/bash ${./install-rex.bash} ${lib.getExe pkgs.curl} ${lib.getExe' pkgs.libxml2 "xmllint"}
    '';

  # Rex's key bindings
  xdg.configFile."rex/init.lua".source = ./init.lua;

  # Rex's settings, from its Settings window. These are Rex's own preference
  # keys, which may change while Rex is in beta. Settings not listed here are
  # left as they are.
  targets.darwin.defaults."com.superlogical.rex" = {
    # Tabs in a sidebar on the left, kept open, without session activity.
    "Workspace.tabStyle" = "vertical";
    "Workspace.sidebarPosition" = "left";
    "Workspace.sidebarCollapsed" = false;
    "Workspace.sidebarShowsActivity" = false;
    # Compact panes, without borders.
    "Workspace.paneDensity" = "compact";
    # Agents don't rename sessions.
    "rex.agents.names-sessions" = false;
  };
}
