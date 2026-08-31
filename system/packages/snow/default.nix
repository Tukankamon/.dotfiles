{pkgs, ...}: {
  environment.systemPackages = [
    (pkgs.stdenv.mkDerivation {
      name = "snow";
      src = pkgs.fetchFromGitea {
        domain = "codeberg.org";
        owner = "Tukankamon";
        repo = "snow";
        rev = "0b8e66f9fc";
        sha256 = "sha256-gNF+jQYCSxe8D3yjruizfR/x63WqNNP4h3Og43VI/84=";
      };
      buildInputs = [(pkgs.haskellPackages.ghcWithPackages (hs: []))];
      # Add this line to buildPhase to change config file
      #cp ${./Config.hs} app/Config.hs
      buildPhase = ''
        make snow
      '';
      installPhase = ''
        mkdir -p $out/bin
        cp build/snow $out/bin/
      '';
    })
  ];
}
