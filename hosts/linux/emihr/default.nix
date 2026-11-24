{
  inputs,
  ...
}:
{
  imports = [
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-pc-ssd

    ./hardware-configuration.nix

    ../../shared/global
    ../shared/global

    ../shared/optional/bluetooth.nix
    ../shared/optional/greetd.nix
    ../shared/optional/pipewire.nix
    ../shared/optional/printing.nix
    ../shared/optional/upower.nix

    ../shared/users/yeldir
  ];

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  networking = {
    hostName = "emihr";
    hostId = "f613e6cb";
  };

  yeldirs = {
    system = {
      sops.enable = true;
      tailscale.enable = true;
      networking = {
        enableNetworkManager = true;
      };

      disks = {
        enable = true;
        initrd-ssh = {
          enable = true;
          ethernetDrivers = [
            "igb" # todo
            "e1000e" # todo
          ];
        };
        zfs = {
          enable = true;
          root = {
            encrypt = true;
            disk = "sdc"; # todo
            reservation = "";
            impermanenceRoot = true;
          };
          storage = {
            enable = false; # todo
          };
        };
      };

      mounts = {
        datengrab.enable = true;
      };
    };

    docker = {
      enable = true;
      enablePersistance = true;
    };
  };

  programs = {
    dconf.enable = true;
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
}
