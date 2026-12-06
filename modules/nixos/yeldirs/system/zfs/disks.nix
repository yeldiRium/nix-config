{
  config,
  lib,
  pkgs,
  ...
}:
let
  authorizedKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE45YijDajl0VRD56CFDgvjDjfF+FuOQ4X3QiqaXfvPQ"
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAg9qep9VXteKPfr6ieU6GbZ6PHOVFsm8tGNiOx+jFyFN+JSe7EdPotvqgV4SvKccPejpzD1KQ6bj55kyB1l/adL8RThQXIDPemY1Wtwncx9/cixbVSMm9F1ATQ6vZ/wwn/nISH5jE8ITJqg2d8eDaZUqTCX2AaNwSbO3qGLXbcHJXJiOXf4P1qQ4Ic1SfXLULsJuwKz9sZrxLOWAgBNZnXpmPo2NUYoHAp00uGThCpkd4Ba/ry6DbGj6IIRkjDf4jFyrTyfXvDesPOGd3JFuRwbLfwbk748d5SzHlPAiedoGu2tMhoB7VBbNqlvwjiW/lQTV2AJiA7eljcaMNIuVz/qwoF4Hc0e3XgFwVOOtT+97KiURI/GBGziX6f40yuQNUCZ0Q1nWvBzn/8nxUBxRNWqQ2crRcRhk0aiGM7V2CPwmM3U5Udxc0Pgmej987O1dNZ7/qqD8VUI0H26p5D3TVHcvW6WUwDPyEKSXGq4wn7fMa0zVYxkdFXHcXkINihYn6jbeaNGoKdwZ7Xxk6/P8Vv5JcWHPgyx7UXVxtQltohgV3lY4PVN/URVZ4lr8Pi+LLhYBpopth+WAE5lBGZuD5q6WV2d2ofn9KIAZco8O1FW5/0A2BBnDwMDHtuzfMU1/kfjrJNpcIXrI6hKeEudUYnBvCYQegQ4fp+xCEFWW11QXJur6T2LVgOj6ggLmGtOVe9ptgZCLecNak4qlyJTXPJ7qjYhw2f+HhHiSwNxEJ2DRAMfgip3oAygv11Anpn6PHVYlY6bR0OI6pQ1xfZhvfEVOKZvbQ5ThmwRo9sMBubvkqrDZo1ydVXCIVikIjliwYwT64OvJ1FDrtB6rv6d4B5cTrzQnCL6+ikq6j3LCfzvum4/NJ3AssDqBSxabrcLjg+p2sPxttEjQcdXnXKkSlK07MquaM9R2bZGw9CbKnEZWKhilXkdnW4PDClVL2mqXu/kTizx7EEclpsdm7EuCfU9yrYFZ3HYMGz46RislauQJuSTugzAcDlXeccKOu1DoVUZKP96/54g73sPYYT9afdiM+VO4AySKuqeOfJcCkNZ/AVYB084jxhxcPjpxZXhc39wmvkTq2QCR1sToJnhfs/su0g00NTTqtpqE+jAmxIvqZKJ284GrfcEfSYLgwSuh4fS1eytAAXDLZ3UCQtOyOuTJSkYEX0g4wKrCdzGZvR4L5WwRFyGxGyuIuD2B2IHOztkkFFFGrbugMlZrS/o7/WV2hyQtxg8/0RFNjD0YidQCIS805lBkNfXG8tyUcDlspkJl5LANmhfNeQzWHcsnbeiJpbSqkXcuwxFvZaYILn27x1+2+NeFn61IyjKz+vaaIEhHCZVGtKQ2PEzpfzYbC9wnCWkxZ01wqN9rloM87VsdpW0VmCi2+3ZiaQsicsB1qj2E0db9Q+fSv9XivNYtWMdT1TZRfZ92vbw27uI4ACqmIam7DF7AOROe9UqRbLRxVMIHYtwnw5bTU8HVwj4CdvnRQuy69roT1OJI2O81dDkVBtZzWR3nB+GXm6UDjWNvDUEuEUwZ2NfNcKG7/Y7t/yJ8QOjkHSYK/sAJQonVblq0UmYdOP7R8wF2xFm/5PllvbtG9/XIfsSZZ6MicBJUesJdT8BRNrsQMtYaYkz1Jl/DJG7FvR+RrJXbQfY1kraXetwXJ/bMXPecW+FJeMW2zre7HfVxcbZJK+vBEU/FNdM5VUyNNUUfLpr9xiG7nPhpJhnOjay65YAVGELybiuBl9Wn7WQ5TEZ5oQn0ehuMEJnOinvfR5gsSDyrTo4A54m/M yeldir@recreate"
  ];
  inherit (config.networking) hostName;

  cfg = config.yeldirs.system.disks;
in
{
  options = {
    yeldirs.system.disks = {
      enable = lib.mkEnableOption "standard disk setup using zfs";

      enableImpermance = lib.mkEnableOption "disk impermanence setup using zfs rollback";

      initrd-ssh = {
        enable = lib.mkEnableOption "initrd-ssh";
        ethernetDrivers = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = ''
            ethernet drivers to load (run "lspci -v | grep -iA8 'network\|ethernet'")
          '';
        };
      };

      zfs = {
        enable = lib.mkEnableOption "zfs";
        arcMax = lib.mkOption {
          type = lib.types.str;
          default = "2147483648";
          description = "maximum size of zfs arc";
        };
        root = {
          encrypt = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          disk = lib.mkOption {
            type = lib.types.str;
            default = "";
            description = ''
              device name for root disk
            '';
          };
          reservation = lib.mkOption {
            type = lib.types.str;
            default = "20GiB";
            description = ''
              zfs reservation
            '';
          };
          impermanenceRoot = lib.mkEnableOption "roll back root on boot";
        };
        storage = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          disks = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = ''
              device names for storage pool
            '';
          };
          mode = lib.mkOption {
            type = lib.types.enum [
              ""
              "mirror"
              "raidz"
            ];
            default = "";
          };
          reservation = lib.mkOption {
            type = lib.types.str;
            default = "20GiB";
            description = ''
              zfs reservation
            '';
          };
        };
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
    })
    (lib.mkIf cfg.enable {
      # impermanence
      environment.persistence = {
        "/persist/system" = {
          enable = true;
          hideMounts = true;
          directories = [
            "/var/log"
            "/var/lib/nixos"
            "/var/lib/systemd/coredump"
          ];
          files = [
            "/etc/machine-id"
          ];
        };
      };
      boot.initrd.systemd.suppressedUnits = [ "systemd-machine-id-commit.service" ];
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
    })
    (lib.mkIf (cfg.enable && cfg.initrd-ssh.enable) {
      # setup initrd ssh to unlock the encrypted drive
      boot = {
        kernelParams = [ "ip=::::${hostName}-initrd::dhcp" ];
        initrd = {
          network.enable = true;
          availableKernelModules = cfg.initrd-ssh.ethernetDrivers;
          network.ssh = {
            enable = true;
            port = 22;
            authorizedKeys = map (
              key: ''command="systemd-tty-ask-password-agent --query" ${key}''
            ) authorizedKeys;
            hostKeys = [ "/etc/ssh/initrd" ];
          };
          secrets = {
            "/etc/ssh/initrd" = "/etc/ssh/initrd";
          };
        };
      };
    })
    (lib.mkIf cfg.zfs.root.impermanenceRoot {
      boot.initrd.systemd.services.rollback = {
        wantedBy = [ "initrd.target" ];
        after = [ "zfs-import-zroot.service" ];
        before = [ "sysroot.mount" ];
        path = [ config.boot.zfs.package ];
        unitConfig.DefaultDependencies = "no";
        serviceConfig.Type = "oneshot";
        script = ''
          zfs rollback -r zroot/root@empty
        '';
      };
    })
    (lib.mkIf (cfg.enable && cfg.zfs.enable) {
      # zfs configuration and devices
      environment.systemPackages = with pkgs; [
        zfs-prune-snapshots
      ];
      boot = {
        # ZFS does not support swapfiles, disable hibernate and set cache max
        kernelParams = [
          "nohibernate"
          "zfs.zfs_arc_max=${cfg.zfs.arcMax}"
        ];
        supportedFilesystems = [
          "zfs"
          "vfat"
          "nfs"
          "ntfs"
          "ext4"
          "exfat"
        ];
        zfs = {
          devNodes = "/dev/disk/by-id/";
          forceImportRoot = false;
        };
      };
      services.zfs = {
        autoScrub.enable = true;
        trim.enable = true;
      };

      disko.devices = {
        disk = lib.mkMerge [
          # SSD root disk and system persistence
          {
            root = {
              type = "disk";
              device = "/dev/${cfg.zfs.root.disk}";
              content = {
                type = "gpt";
                partitions = {
                  esp = {
                    label = "EFI";
                    name = "ESP";
                    size = "2048M";
                    type = "EF00";
                    content = {
                      type = "filesystem";
                      format = "vfat";
                      mountpoint = "/boot";
                    };
                  };
                  luks = lib.mkIf cfg.zfs.root.encrypt {
                    size = "100%";
                    content = {
                      type = "luks";
                      name = "crypt-root";
                      settings.allowDiscards = true;
                      passwordFile = "/persist/luks/secret.key";
                      content = {
                        type = "zfs";
                        pool = "zroot";
                      };
                    };
                  };
                  notluks = lib.mkIf (!cfg.zfs.root.encrypt) {
                    size = "100%";
                    content = {
                      type = "zfs";
                      pool = "zroot";
                    };
                  };
                };
              };
            };
          }

          (lib.mkIf cfg.zfs.storage.enable
            # hdd raid storage pool
            (
              lib.mkMerge (
                map (diskname: {
                  "${diskname}" = {
                    type = "disk";
                    device = "/dev/${diskname}";
                    content = {
                      type = "gpt";
                      partitions = {
                        luks = {
                          size = "100%";
                          content = {
                            type = "luks";
                            name = "stg${diskname}";
                            settings.allowDiscards = true;
                            passwordFile = "/persist/luks/secret.key";
                            content = {
                              type = "zfs";
                              pool = "zstorage";
                            };
                          };
                        };
                      };
                    };
                  };
                }) cfg.zfs.storage.disks
              )
            )
          )
        ];
        zpool = {
          zroot = {
            type = "zpool";
            rootFsOptions = {
              canmount = "off";
              checksum = "edonr";
              compression = "zstd";
              dnodesize = "auto";
              mountpoint = "none";
              normalization = "formD";
              relatime = "on";
              "com.sun:auto-snapshot" = "false";
            };
            options = {
              ashift = "12";
              autotrim = "on";
            };
            datasets = {
              reserved = lib.mkIf (cfg.zfs.root.reservation != "") {
                # zfs gets in trouble when a pool gets too full.
                # shrink this reserved dataset when all the other datasets are
                # at capacity.
                options = {
                  canmount = "off";
                  mountpoint = "none";
                  reservation = "${cfg.zfs.root.reservation}";
                };
                type = "zfs_fs";
              };
              etcssh = {
                type = "zfs_fs";
                options.mountpoint = "legacy";
                mountpoint = "/etc/ssh";
                options."com.sun:auto-snapshot" = "false";
                postCreateHook = "zfs snapshot zroot/etcssh@empty";
              };
              persist = {
                type = "zfs_fs";
                options.mountpoint = "legacy";
                mountpoint = "/persist";
                options."com.sun:auto-snapshot" = "false";
                postCreateHook = "zfs snapshot zroot/persist@empty";
              };
              nix = {
                type = "zfs_fs";
                options.mountpoint = "legacy";
                mountpoint = "/nix";
                options = {
                  atime = "off";
                  canmount = "on";
                  "com.sun:auto-snapshot" = "false";
                };
                postCreateHook = "zfs snapshot zroot/nix@empty";
              };
              root = {
                type = "zfs_fs";
                options.mountpoint = "legacy";
                options."com.sun:auto-snapshot" = "false";
                mountpoint = "/";
                postCreateHook = ''
                  zfs snapshot zroot/root@empty
                '';
              };
            };
          };
          zstorage = lib.mkIf cfg.zfs.storage.enable {
            type = "zpool";
            mode = cfg.zfs.storage.mode;
            rootFsOptions = {
              canmount = "off";
              checksum = "edonr";
              compression = "zstd";
              dnodesize = "auto";
              mountpoint = "none";
              normalization = "formD";
              relatime = "on";
              "com.sun:auto-snapshot" = "false";
            };
            options = {
              ashift = "12";
              autotrim = "on";
            };
            datasets = {
              reserved = {
                type = "zfs_fs";
                options = {
                  canmount = "off";
                  reservation = cfg.zfs.storage.reservation;
                };
              };
              storage = {
                type = "zfs_fs";
                mountpoint = "/storage";
                options = {
                  mountpoint = "legacy";
                  atime = "off";
                  canmount = "on";
                  "com.sun:auto-snapshot" = "false";
                };
              };
            };
          };
        };
      };

      fileSystems = {
        "/etc/ssh".neededForBoot = true;
        "/nix".neededForBoot = true;
        "/persist".neededForBoot = true;
      };
    })
  ];
}
