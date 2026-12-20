{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-gpu-amd
    inputs.hardware.nixosModules.common-pc-ssd

    ./hardware-configuration.nix
    (import ./disko.nix { device = "/dev/nvme0n1"; })

    ../../shared/global
    ../shared/global

    ../shared/optional/gaming
    ../shared/optional/bluetooth.nix
    ../shared/optional/filesystems.nix
    ../shared/optional/greetd.nix
    ../shared/optional/persistence.nix
    ../shared/optional/pipewire.nix
    ../shared/optional/printing.nix
    ../shared/optional/upower.nix

    ../shared/users/yeldir
  ];

  # for citrix
  nixpkgs.config.permittedInsecurePackages = [
    "libsoup-2.74.3"
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  environment.systemPackages = with pkgs; [
  ];

  networking = {
    hostName = "recreate";
    hostId = "5444b7b4";
  };

  services.udev.packages = [
    pkgs.qmk-udev-rules
  ];

  yeldirs = {
    system = {
      backup = {
        enable = true;
        sshKeyPath = "/home/yeldir/.ssh/hleutloff";
        patterns = ''
          - "R /persist"
          - "! persist/system/var/lib/docker"
          - "! persist/system/var/lib/systemd/coredump"
          - "! persist/home/yeldir/.local/share/bottles"
          - "! persist/home/yeldir/.local/share/Steam"
          - "! persist/home/yeldir/.ollama"
          - "! persist/home/yeldir/go"
          - "! persist/home/yeldir/Games"
          - "! persist/home/yeldir/querbeet/stuff/temp"
          - "! persist/home/yeldir/querbeet/workspace/private/qmk_firmware"
          - "! persist/home/yeldir/querbeet/workspace/vendor"
          - "- **/node_modules/**"
          - "- **/.devenv/**"
          - "- **/.devenv.*/**"
          - "+ persist/home/**"
          - "+ persist/system/**"
        '';
      };
      networking = {
        enableNetworkManager = true;
      };
      sops.enable = true;
      tailscale.enable = true;
      quiet-boot.enable = true;

      mounts = {
        datengrab.enable = true;
      };
    };

    docker = {
      enable = true;
      enablePersistence = true;
      pruneImages = true;
    };
  };

  programs = {
    dconf.enable = true;
  };

  hardware.logitech.wireless = {
    enable = true;
    enableGraphical = true;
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
  system.stateVersion = "24.05"; # Did you read the comment?
}
