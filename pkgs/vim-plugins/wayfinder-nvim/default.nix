{
  vimUtils,
  fetchFromGitHub,
}:
vimUtils.buildVimPlugin rec {
  pname = "wayfinder-nvim";
  version = "v0.3.1";
  dontBuild = true;
  src = fetchFromGitHub {
    owner = "error311";
    repo = "wayfinder.nvim";
    rev = version;
    sha256 = "sha256-ydIZ5vSgd0dmkYfbnO8pkxpakYqQFZQ7GivRmzuFqbQ=";
  };
  meta.homepage = "https://github.com/error311/wayfinder.nvim";
}
