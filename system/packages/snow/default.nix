{pkgs, ...}: {
  environment.systemPackages = [
    (pkgs.stdenv.mkDerivation {
      name = "snow";
      src = pkgs.fetchFromGitea {
        domain = "codeberg.org";
        owner = "Tukankamon";
        repo = "snow";
        rev = "222cd6bb84";
        sha256 = "sha256-4nGBqNLw7m29Lkh+I+KzYtL2993TCJGLJtUgzq+28pQ=";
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
