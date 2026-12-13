{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: 
let
  cfg = config.modules.boot;

in {
  imports = [inputs.lanzaboote.nixosModules.lanzaboote];
  options.modules.boot = {
    enable = lib.mkEnableOption "sets the boot config for the pc" // {default = true;};
    secureBoot = lib.mkEnableOption "Enable secure boot with lanzaboote";
  };

  config = lib.mkIf cfg.enable {
    boot.lanzaboote = {
      enable = cfg.secureBoot;
      # Could cause problems is this is not setup imperatively
      pkiBundle = "/var/lib/sbctl";
    };

    boot.loader = {
        # From https://nix-community.github.io/lanzaboote/getting-started/prepare-your-system.html:
        # Lanzaboote currently replaces the systemd-boot module.
        systemd-boot.enable = !cfg.secureBoot;
        # Has to be on for secureboot
        efi.canTouchEfiVariables = true || cfg.secureBoot; 
        timeout = 5;
        grub = {
          enable = !config.boot.loader.systemd-boot.enable && !cfg.secureBoot;
          devices = ["nodev"];
          efiSupport = true;
          useOSProber = true; #Detects other operating systems automatically
          #splashImage = ./../../other/images/matrix-options.png;

          # This is from a custom overlay
          theme = pkgs.bsol-grub;
          extraEntries = ''
            menuentry "Reboot" {
                reboot
            }
          '';
        };
      };

    boot.kernelModules = [
        "snd-seq" # Support for MIDI and musical software (ALSA)
        "snd-rawmidi" # Raw MIDI interface for hardware controller
      ];
    boot.kernelParams = ["kvm.enable_virt_at_load=0"]; # For virtualbox

    boot.plymouth = {
        enable = false;
        theme = "spinfinity";
    };

    # Doesnt work for gparted and rpi-imager
    security.polkit.enable = true; # I think this is also needed
  };
}
