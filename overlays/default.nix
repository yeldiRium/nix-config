{
  inputs,
  ...
}:
{
  additions =
    final: prev:
    import ../pkgs { pkgs = final; }
    // {
      vimExtraPlugins = (prev.vimExtraPlugins or { }) // import ../pkgs/vim-plugins { pkgs = final; };
    };

  staging-packages = final: _: {
    staging = import inputs.nixpkgs-staging {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };
  unstable-packages = final: _: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      config.allowUnfree = true;
    };
  };
}
