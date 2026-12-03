{
  config,
  lib,
  pkgs,
  ...
}:
let
  homeCfgs = config.home-manager.users;
  homeSharePaths = lib.mapAttrsToList (_: v: "${v.home.path}/share") homeCfgs;

  # https://github.com/rharish101/ReGreet/issues/95#issuecomment-2490327065
  vars = ''XDG_DATA_DIRS="$XDG_DATA_DIRS:${lib.concatStringsSep ":" homeSharePaths}" GTK_USE_PORTAL=0 GSK_RENDERER=ngl'';

  yeldirCfg = homeCfgs.yeldir;

  sway-kiosk =
    command:
    "${lib.getExe pkgs.sway} --config ${pkgs.writeText "kiosk.config" ''
      input * {
        xkb_layout "de"
      }
      output * bg #000000 solid_color
      xwayland disable
      input "type:touchpad" {
        tap enabled
      }
      exec '${vars} ${command}; ${pkgs.sway}/bin/swaymsg exit'
    ''}";
in
{
  users.extraUsers.greeter = {
    # For caching and such
    home = "/tmp/greeter-home";
    createHome = true;
  };

  # TODO[26.11]: has been renamed in 26.11 to services.displayManager.regreet
  programs.regreet = {
    inherit (yeldirCfg.gtk) iconTheme theme;

    enable = true;
    font = yeldirCfg.fontProfiles.regular;
    cursorTheme = {
      inherit (yeldirCfg.home.pointerCursor) name package;
    };
    settings.background = {
      path = yeldirCfg.wallpaper;
      fit = "Cover";
    };
  };
  services.greetd = {
    enable = true;
    settings.default_session.command = sway-kiosk (lib.getExe config.programs.regreet.package);
  };

  security.pam.services.greetd.enableGnomeKeyring = true;

  environment.persistence = {
    "/persist/system" = {
      directories = [
        "/var/lib/regreet"
      ];
    };
  };
}
