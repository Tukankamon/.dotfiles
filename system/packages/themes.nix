{pkgs, ...}: let
  cursorColor = "cyan";
in {
  nixpkgs.overlays = [
    (final: _: {
      # From https://github.com/Tukankamon/Future-cursors
      # For the most up to date version import its flake in the github repo
      future = final.stdenvNoCC.mkDerivation {
        pname = "future-cursors";
        version = "2025-11-29";
        src = pkgs.fetchFromGitHub {
          owner = "Tukankamon";
          repo = "future-cursors";
          rev = "a180aa8fc48a42dff758b06c4a10aafacf1edd49";
          sha256 = "sha256-k3nD4FHKFNWwAbd4aI46HSldoqQABn0IyCcERy/b/N4=";
        };
        installPhase = ''
          runHook preInstall

          install -dm 755 $out/share/icons/future-cursors
          cp -rL dist/${cursorColor}/* $out/share/icons/future-cursors

          runHook postInstall
        '';
      };

      bsol-grub = pkgs.stdenv.mkDerivation {
        pname = "bsol";
        version = "1.0";
        src = pkgs.fetchFromGitHub {
          # Windows blue screen theme, default font is ugly af. Too cumbersome to change
          owner = "harishnkr";
          repo = "bsol";
          rev = "afcc66069d104e4c02bc962e6bebd9c453c0f163";
          hash = "sha256-cj8yfdnR0n814piUZowUKEB2n9CWlsC97DScqxn7Cto=";
        };
        installPhase = "cp -r bsol \$out";
      };
    })];

  environment.variables = {
    # Must also be set in the config file of the DE
    XCURSOR_THEME = "future-cursors";
    XCURSOR_SIZE = "24";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  qt = {
    enable = true;
    platformTheme = "qt5ct";
    style = "kvantum";
  };
  environment.etc."xdg/Kvantum/kvantum.kvconfig".text = ''
    [General]
    theme=Nordic
  '';

  environment.systemPackages = with pkgs; [
    future
    #QT
    libsForQt5.qtstyleplugin-kvantum
    kdePackages.qtstyleplugin-kvantum
    nordic

    # Idk if latex should go here or in another file #TODO
    pandoc
    (texliveBasic.withPackages (
      ps:
        with ps; [
          scheme-basic
          texlivePackages.beamerthemenord
        ]
    ))
  ];
}
