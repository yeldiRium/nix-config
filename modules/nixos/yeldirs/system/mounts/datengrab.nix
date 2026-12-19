{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.yeldirs.system.mounts.datengrab;
in
{
  options = {
    yeldirs.system.mounts.datengrab.enable = lib.mkEnableOption "Enable mount datengrab";
  };
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      sshfs
    ];

    programs.ssh = {
      extraConfig = ''
        Host datengrab
          User yeldir
          IdentityFile ${config.users.users.yeldir.home}/.ssh/hleutloff
      '';
      knownHosts = {
        datengrab = {
          publicKey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCQXiXheVwfEM7JcYXBRwEILQMnrXF3DJb+RnHgNlE3a+sflfdBR6IEW+V1mYi36H976oPpIgvG7hN6h9ONDY03y/x/7Fc5T1DwI6urhdKfhF9tQp+NPzltcFJw5/gncHE3Ehqee4cSW/Qxb4tFFgMLLYzqVvEj83qhXGAOw2DWqUHiTAGG0CZL7wMTRuDnTYZAEHH1/TmZidWLxQlfnz/KLf//YI/WgSMKUnFG8BexnzwGoBTHUkC85CdmKJLLCMu1pYQ83ZE0LkKBQ5yfiejRUAbYOgzzo7pvu5AQiHpiWEkGEq697lnTBgKgTPVHfEDSR3NzoQqe2Nf79E/Uug4MKxSnJL9dNFKDcKjTnvvQu00pTTv6zEHmsdxVAwXRpcngZ61etY32JdgLZN8u8es19UvDCHX9PtjfZh+JtRZ2bKFW+5hVEuuHClHF+DeZhJmCGeeTxcJ+sfKCutsRgypOsQHHF+/9hLnpNmHh1TyoZzLbSdzXGsfzHx6a57FbFMzY2oIYtqQ3fTDKZe/ZMsabgg/NcgdDAfUzpHlf8noTrMCaG2Nl/ZSVRcmMthOmVM4uUsONUdWqL19MjowEkaNC2yfV7TXGiU1IHEp2lF+OY3kf0lvlyC6aP2vfOyQLj4ULsiXayYuID+BSmbGYqcJUhpCb9h/3P+elxvqDfcHalw==";
        };
      };
    };

    systemd.mounts = [
      {
        type = "fuse.sshfs";
        mountConfig = {
          Options = "allow_other";
        };
        what = "datengrab:/storage";
        where = "/mnt/datengrab";
      }
    ];

    systemd.automounts = [
      {
        wantedBy = [ "multi-user.target" ];
        automountConfig = {
          TimeoutIdleSec = "600";
        };
        where = "/mnt/datengrab";
      }
    ];
  };
}
