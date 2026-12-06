{
  config,
  inputs,
  pkgs,
  ...
}:
let
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  imports = [
    inputs.home-manager.nixosModules.default
    ../../../../shared/optional/home-manager.nix
  ];

  users.mutableUsers = false;
  users.users.yeldir = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = ifTheyExist [
      "audio"
      "docker"
      "git"
      "networkmanager"
      "video"
      "wheel"
      "nix-ops"
    ];

    home = "/home/yeldir";
    createHome = true;

    hashedPasswordFile = config.sops.secrets.password.path;

    openssh.authorizedKeys.keys = [
      # change this to your ssh key
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE45YijDajl0VRD56CFDgvjDjfF+FuOQ4X3QiqaXfvPQ"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAg9qep9VXteKPfr6ieU6GbZ6PHOVFsm8tGNiOx+jFyFN+JSe7EdPotvqgV4SvKccPejpzD1KQ6bj55kyB1l/adL8RThQXIDPemY1Wtwncx9/cixbVSMm9F1ATQ6vZ/wwn/nISH5jE8ITJqg2d8eDaZUqTCX2AaNwSbO3qGLXbcHJXJiOXf4P1qQ4Ic1SfXLULsJuwKz9sZrxLOWAgBNZnXpmPo2NUYoHAp00uGThCpkd4Ba/ry6DbGj6IIRkjDf4jFyrTyfXvDesPOGd3JFuRwbLfwbk748d5SzHlPAiedoGu2tMhoB7VBbNqlvwjiW/lQTV2AJiA7eljcaMNIuVz/qwoF4Hc0e3XgFwVOOtT+97KiURI/GBGziX6f40yuQNUCZ0Q1nWvBzn/8nxUBxRNWqQ2crRcRhk0aiGM7V2CPwmM3U5Udxc0Pgmej987O1dNZ7/qqD8VUI0H26p5D3TVHcvW6WUwDPyEKSXGq4wn7fMa0zVYxkdFXHcXkINihYn6jbeaNGoKdwZ7Xxk6/P8Vv5JcWHPgyx7UXVxtQltohgV3lY4PVN/URVZ4lr8Pi+LLhYBpopth+WAE5lBGZuD5q6WV2d2ofn9KIAZco8O1FW5/0A2BBnDwMDHtuzfMU1/kfjrJNpcIXrI6hKeEudUYnBvCYQegQ4fp+xCEFWW11QXJur6T2LVgOj6ggLmGtOVe9ptgZCLecNak4qlyJTXPJ7qjYhw2f+HhHiSwNxEJ2DRAMfgip3oAygv11Anpn6PHVYlY6bR0OI6pQ1xfZhvfEVOKZvbQ5ThmwRo9sMBubvkqrDZo1ydVXCIVikIjliwYwT64OvJ1FDrtB6rv6d4B5cTrzQnCL6+ikq6j3LCfzvum4/NJ3AssDqBSxabrcLjg+p2sPxttEjQcdXnXKkSlK07MquaM9R2bZGw9CbKnEZWKhilXkdnW4PDClVL2mqXu/kTizx7EEclpsdm7EuCfU9yrYFZ3HYMGz46RislauQJuSTugzAcDlXeccKOu1DoVUZKP96/54g73sPYYT9afdiM+VO4AySKuqeOfJcCkNZ/AVYB084jxhxcPjpxZXhc39wmvkTq2QCR1sToJnhfs/su0g00NTTqtpqE+jAmxIvqZKJ284GrfcEfSYLgwSuh4fS1eytAAXDLZ3UCQtOyOuTJSkYEX0g4wKrCdzGZvR4L5WwRFyGxGyuIuD2B2IHOztkkFFFGrbugMlZrS/o7/WV2hyQtxg8/0RFNjD0YidQCIS805lBkNfXG8tyUcDlspkJl5LANmhfNeQzWHcsnbeiJpbSqkXcuwxFvZaYILn27x1+2+NeFn61IyjKz+vaaIEhHCZVGtKQ2PEzpfzYbC9wnCWkxZ01wqN9rloM87VsdpW0VmCi2+3ZiaQsicsB1qj2E0db9Q+fSv9XivNYtWMdT1TZRfZ92vbw27uI4ACqmIam7DF7AOROe9UqRbLRxVMIHYtwnw5bTU8HVwj4CdvnRQuy69roT1OJI2O81dDkVBtZzWR3nB+GXm6UDjWNvDUEuEUwZ2NfNcKG7/Y7t/yJ8QOjkHSYK/sAJQonVblq0UmYdOP7R8wF2xFm/5PllvbtG9/XIfsSZZ6MicBJUesJdT8BRNrsQMtYaYkz1Jl/DJG7FvR+RrJXbQfY1kraXetwXJ/bMXPecW+FJeMW2zre7HfVxcbZJK+vBEU/FNdM5VUyNNUUfLpr9xiG7nPhpJhnOjay65YAVGELybiuBl9Wn7WQ5TEZ5oQn0ehuMEJnOinvfR5gsSDyrTo4A54m/M yeldir@recreate"
    ];
  };

  sops.secrets.password = {
    sopsFile = ../../../../../home/yeldir/secrets.yaml;
    neededForUsers = true;
  };

  home-manager.users.yeldir = import ../../../../../home/yeldir/${config.networking.hostName}.nix;

  security.pam.services = {
    swaylock = { };
  };
}
