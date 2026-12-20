{
  inputs,
  ...
}:
{
  imports = [
    inputs.hardware.nixosModules.common-pc-ssd
    ./hardware-configuration.nix

    ../../shared/global
    ../shared/global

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
    hostName = "datengrab";
    hostId = "36ab3def";
  };

  yeldirs = {
    system = {
      sops.enable = true;
      tailscale.enable = true;
      remote-shutdown.enable = true;
      gitops = {
        enable = true;
        openFirewallForInterfaces = [
          "br-01c79d712ed8"
        ];
      };

      disks = {
        enable = true;
        initrd-ssh = {
          enable = true;
          ethernetDrivers = [
            "igb"
            "e1000e"
          ];
        };
        zfs = {
          enable = true;
          root = {
            encrypt = true;
            disk = "sdc";
            reservation = "";
            impermanenceRoot = true;
          };
          storage = {
            enable = true;
            disks = [
              "sda"
              "sdb"
              "sdd"
              "sde"
            ];
            mode = "raidz";
            reservation = "20GiB";
          };
        };
      };
    };

    docker = {
      enable = true;
      storageRoot = "/storage/docker";
      pruneImages = true;
    };
  };

  services = {
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
      };
    };

    borgbackup = {
      repos = {
        recreate = {
          path = "/storage/borg/recreate";
          authorizedKeys = [
            "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAg9qep9VXteKPfr6ieU6GbZ6PHOVFsm8tGNiOx+jFyFN+JSe7EdPotvqgV4SvKccPejpzD1KQ6bj55kyB1l/adL8RThQXIDPemY1Wtwncx9/cixbVSMm9F1ATQ6vZ/wwn/nISH5jE8ITJqg2d8eDaZUqTCX2AaNwSbO3qGLXbcHJXJiOXf4P1qQ4Ic1SfXLULsJuwKz9sZrxLOWAgBNZnXpmPo2NUYoHAp00uGThCpkd4Ba/ry6DbGj6IIRkjDf4jFyrTyfXvDesPOGd3JFuRwbLfwbk748d5SzHlPAiedoGu2tMhoB7VBbNqlvwjiW/lQTV2AJiA7eljcaMNIuVz/qwoF4Hc0e3XgFwVOOtT+97KiURI/GBGziX6f40yuQNUCZ0Q1nWvBzn/8nxUBxRNWqQ2crRcRhk0aiGM7V2CPwmM3U5Udxc0Pgmej987O1dNZ7/qqD8VUI0H26p5D3TVHcvW6WUwDPyEKSXGq4wn7fMa0zVYxkdFXHcXkINihYn6jbeaNGoKdwZ7Xxk6/P8Vv5JcWHPgyx7UXVxtQltohgV3lY4PVN/URVZ4lr8Pi+LLhYBpopth+WAE5lBGZuD5q6WV2d2ofn9KIAZco8O1FW5/0A2BBnDwMDHtuzfMU1/kfjrJNpcIXrI6hKeEudUYnBvCYQegQ4fp+xCEFWW11QXJur6T2LVgOj6ggLmGtOVe9ptgZCLecNak4qlyJTXPJ7qjYhw2f+HhHiSwNxEJ2DRAMfgip3oAygv11Anpn6PHVYlY6bR0OI6pQ1xfZhvfEVOKZvbQ5ThmwRo9sMBubvkqrDZo1ydVXCIVikIjliwYwT64OvJ1FDrtB6rv6d4B5cTrzQnCL6+ikq6j3LCfzvum4/NJ3AssDqBSxabrcLjg+p2sPxttEjQcdXnXKkSlK07MquaM9R2bZGw9CbKnEZWKhilXkdnW4PDClVL2mqXu/kTizx7EEclpsdm7EuCfU9yrYFZ3HYMGz46RislauQJuSTugzAcDlXeccKOu1DoVUZKP96/54g73sPYYT9afdiM+VO4AySKuqeOfJcCkNZ/AVYB084jxhxcPjpxZXhc39wmvkTq2QCR1sToJnhfs/su0g00NTTqtpqE+jAmxIvqZKJ284GrfcEfSYLgwSuh4fS1eytAAXDLZ3UCQtOyOuTJSkYEX0g4wKrCdzGZvR4L5WwRFyGxGyuIuD2B2IHOztkkFFFGrbugMlZrS/o7/WV2hyQtxg8/0RFNjD0YidQCIS805lBkNfXG8tyUcDlspkJl5LANmhfNeQzWHcsnbeiJpbSqkXcuwxFvZaYILn27x1+2+NeFn61IyjKz+vaaIEhHCZVGtKQ2PEzpfzYbC9wnCWkxZ01wqN9rloM87VsdpW0VmCi2+3ZiaQsicsB1qj2E0db9Q+fSv9XivNYtWMdT1TZRfZ92vbw27uI4ACqmIam7DF7AOROe9UqRbLRxVMIHYtwnw5bTU8HVwj4CdvnRQuy69roT1OJI2O81dDkVBtZzWR3nB+GXm6UDjWNvDUEuEUwZ2NfNcKG7/Y7t/yJ8QOjkHSYK/sAJQonVblq0UmYdOP7R8wF2xFm/5PllvbtG9/XIfsSZZ6MicBJUesJdT8BRNrsQMtYaYkz1Jl/DJG7FvR+RrJXbQfY1kraXetwXJ/bMXPecW+FJeMW2zre7HfVxcbZJK+vBEU/FNdM5VUyNNUUfLpr9xiG7nPhpJhnOjay65YAVGELybiuBl9Wn7WQ5TEZ5oQn0ehuMEJnOinvfR5gsSDyrTo4A54m/M yeldir@recreate"
          ];
        };
        pistachio = {
          path = "/storage/borg/pistachio";
          authorizedKeys = [
            "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVALgd8dZSVSwo+1Yx6afN3ZjnawS0mlHq21RGEBnTiv9y4/ztK5X1qO+lqUQqTf0ZDEcewvrkAS3naX0Usk2lvXvCzr8GEQWnX5NQztCVU6yRMgXMwyBDR+fdZiW+lx2Y/wGmSNiPVzkPh0M5v0gIX5RgKgWHn3+NAXSmuliEA4ZC+XkybyJ/w5KBQe/JqFVIWXlwEJjPB+8kl4JVZv/2ogPKBZiq1uT6aUPoOIohE80h/LxwPrlBMHSvbLdWwAhHjWj+rfIyQZYmT1rdNraFUI1yxyQLXlKK6uJS6Ghc8JLFq3sFue3YwyJXwOLLn0GA8AKS2KHBEAFMY3Vh+wDtMuf8lE8dn6Ew2Y1K4LIl6sN/wGhwB6Ea3OaxMEvy12G8NYlYF55WUNpD+2bsGxU0tFZvs5i8n9uMOnDBaf6Ulz3Yk0U7cyL502DGQZXP/XashxV6EMOuA43T46uHfYnzPxEANvWbp/Ea+7spgZ6VG5QvIusoUyQmuIt+hBapTuhIJPbUvYJCXc91B5uAA83ITaOA69Ck8cB+lhhI2i1T6pZp7J6b7kpS5a53musMMoHmGsaZA+3H0MFuwpHCI6pB0PcSeDbqE0Aac5UXbniVqUmUQ+mpkJSvZHfObYz4h73WyNqDgYNCcujBlMCHbAhH1iR1rM0/H3hDDCgkED3U0iTkdqldMsvbLG8JHXdc1AJ63hS1nGo+KF9ADFKgdqX+GWTq/XAGDvSjOp0adwi4tT2W/RXPh/Wt7jP4MeQGXeB0LS70O6XjwkGuOqYwqiWdqT0lcI2nBHT5m6ew8vb32mjFs04KgOjm4iAsLFf4mPIL6hHFpGldXTOMxutMvjjRSPOPT5s5QZy3rI/aHIas89p/0Owt3kffVE8DCdZDGmiJjURJzjPY+y7hv+5xXRPt168/dyiwsuwedwDQZUAXIrUheIN+gD/D/XZfCkylQIyCCsrsJvux0eiKi2KGcAXT1G4tCsLMA+VNmqPoXK6afLsebeAP0CtJ2DNUPJRpOBjL4NiPbQ/QS7Dz8mYIUD+1x6ZQgVtBB2QCyOeRRGTizYZy/3B0nesknp2ByCmlg7pcNb2uhx4MnKR4UR3kcEGXIDHtu8Lt4ta/UiwWxDlubd6ehDUuoXs09j7A3lImKBbJcu8QSBlgko9we86DWQ19WG1BhKLZ5FmYqbI9awJOmRx1gI3K+rAKyaTgZIIm63kCbqQZsjUDMBEZC52Zd9HNe1emTCK7trzDtUx9/jerd57uTgwvfdE03DvaYlpwe4QrOD0snvRIjqzQZ5tsFdX3rh7EIKox1OEfBAC1HrKtBJbCeTZ3crOfMWMI9cEu0aFEJRh2Q0gCeaYrVszCcVc3VX/sfe3pdVw1/dg2m70lVyMh5/ubUlxm5ftOQf4j0ibFtKBs+iia+SZk/YLsVcPcFC0rE2O9wVK3Ze1BAmRjt8koDUcZu7TeW09t0H3fg57AJJpXtaszxSgWiQhjrZpXM24LZpHOYZIW/z/BPn6jGtsKqoOJyfR/+AUlLgqUOyz6DHxiFDAROS8htA7fOsgLh6614PwmX0T6i93lIx9u5ITAMeOoVyDTjfhF1kiEZPHFJyjemH88FPnIVFn2Hu47ZsU5JDoKD3WmxPmTmmk7DmBQBg1Bi68G9meoAjcjmEqcWMoltTZl7FLDZfw6DNomxR8LznXvxNKc5XhmIWNP6sTYL0YoVZRg8G9bT0L93/3s5YjZD71ZKtBMecfqb+j4KHWaJBjvDXXZ288czS+XxT4+pWoAEL9F02vwq+EcWDRmM yeldir@pistachio"
          ];
        };
      };
    };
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
