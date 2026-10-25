{pkgs, ...}: let
  hpkgs = pkgs.haskellPackages;
  src = pkgs.fetchFromGitea {
    domain = "codeberg.org";
    owner = "Tukankamon";
    repo = "snow";
    rev = "bf9bfe2c8a";
    sha256 = "sha256-mavqdSeASjr0V89XIWLQ9b20/4rBSR4lotEXMOPg1bU=";
  };
in {
  environment.systemPackages = [
    (hpkgs.callCabal2nix "snow" src {})
    /*
                                         .overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        cp ${configFile} app/Config.hs
      '';
    });
    */
  ];
}
