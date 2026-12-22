{
  config,
  lib,
  ...
}:
let
  inherit (config.networking) hostName;
  cfg = config.yeldirs.system.backup;
in
{
  options = {
    yeldirs.system.backup = {
      # When adding a new host, first declare the repository in datengrab's host config.
      # Then initialize the repo by running
      # > borgmatic repo-create --repository ssh://borg@backup/storage/borg/<hostname> --encryption repokey
      # Afterwards follow the instructions for exporting the repo key.

      enable = lib.mkEnableOption "backups";
      sshKeyPath = lib.mkOption {
        type = lib.types.path;
        example = "/home/yeldir/.ssh/hleutloff";
        description = "SSH key to use for accessing the repo. You need to create a new one for each repository";
      };
      patterns = lib.mkOption {
        type = lib.types.lines;
        default = "";
        example = ''
          - "R /persist"
          - "- home/yeldir/.local/share/Steam"
        '';
        description = "A list of borg patterns. See borg help patterns for more information.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.nixpkgs.hostPlatform.isLinux;
        message = "Backups are only available on linux";
      }
      {
        assertion = cfg.sshKeyPath != null;
        message = "The ssh key to access the backup server must be configured for borg backups to work.";
      }
      {
        assertion = cfg.patterns != "";
        message = "At least one pattern must be configured for borg backups to work.";
      }
    ];

    services.borgmatic = {
      enable = true;
    };
    systemd.timers.borgmatic.enable = false;

    environment = {
      shellAliases = {
        "backup-create" = "sudo borgmatic create --verbosity 1 --list --stats";
      };

      etc = {
        "borgmatic.d/${hostName}.yaml" = {
          text = ''
            repositories:
            - label: ${hostName}
              path: ssh://borg@backup/storage/borg/${hostName}
            patterns:
            ${cfg.patterns}
          '';
        };
      };

      sessionVariables = {
        BORG_PASSCOMMAND = "cat /run/secrets/borg-encryption";
      };
    };

    programs.ssh.extraConfig = ''
      Host backup
        HostName datengrab.yeldir.de
        User borg
        IdentityFile ${cfg.sshKeyPath}
    '';

    sops.secrets."borg-encryption" = {
      sopsFile = ../../../../hosts/linux/${hostName}/secrets.yaml;
    };
  };
}
