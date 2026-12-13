{pkgs, ...}: let
  #hpkgs = pkgs.haskellPackages;
  src = pkgs.fetchFromGitea {
    domain = "codeberg.org";
    owner = "Tukankamon";
    repo = "snow";
    rev = "d5fd457fe3";
    sha256 = "sha256-x0hFBrmYIM0uCktGWp6UEIexi8FmnjUj93vo6aqeP4o=";
  };
in {
  environment.systemPackages = [
    (pkgs.callPackage "${src}/package.nix" {
      #configFile = ;
    })
  ];
}
