{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.yeldirs.cli.ops.bitwarden;
in
{
  options = {
    yeldirs.cli.ops.bitwarden = {
      enable = lib.mkEnableOption "bitwarden";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      bitwarden-cli
    ];

    home.persistence = {
      "/persist" = {
        directories = [
          ".config/Bitwarden CLI"
        ];
      };
    };
  };
}
