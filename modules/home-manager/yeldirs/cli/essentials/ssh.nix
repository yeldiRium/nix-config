{
  config,
  lib,
  ...
}:
let
  inherit (config.yeldirs.cli) essentials;
  cfg = config.yeldirs.cli.essentials.ssh;
in
{
  options = {
    yeldirs.cli.essentials.ssh = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = essentials.enable;
      };
      excludePrivate = lib.mkEnableOption "exclude private configs";
    };
  };

  config = lib.mkIf cfg.enable {
    programs = {
      ssh = {
        enable = true;
        enableDefaultConfig = false;
        # TODO[26.11]: there is a new option `hosts` that allow structured de-
        # claration of hosts instead of using `settings`.
        settings = {
          "github.com" = {
            user = "git";
            identityFile = "~/.ssh/hleutloff-rsa";
          };
          "git.staubwolke.org" = {
            user = "git";
            identityFile = "~/.ssh/hleutloff-rsa";
            port = 30022;
          };
        }
        // (
          if cfg.excludePrivate then
            { }
          else
            {
              "datengrab" = {
                user = "yeldir";
                identityFile = "~/.ssh/hleutloff";
              };
              "heck" = {
                hostname = "yeldirium.de";
                user = "yeldir";
                identityFile = "~/.ssh/hleutloff-rsa";
              };
              "pistachio" = {
                hostname = "pistachio";
                user = "yeldir";
                identityFile = "~/.ssh/hleutloff";
              };
            }
        );
      };
    };

    home = {
      persistence = {
        "/persist" = {
          directories = [
            ".ssh"
          ];
        };
      };
    };
  };
}
