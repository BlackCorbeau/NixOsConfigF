# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{ config, pkgs, pkgs-stable, pkgs-pinned, lib, inputs,  ... }:

{
  imports = [
      ./modules/grab.nix
      ./modules/swap.nix
      ./modules/intel.nix
      ./modules/grab.nix
      ./modules/thinkpad.nix
      ./modules/fingerprint.nix
      ./secrets/secrets.nix
      ./modules/syncthing.nix
      ./modules/bottles.nix

    (import ../modules/common.nix {
      inherit lib;
      inherit inputs;
      hostname = "ThinkPad";
    })

    (import ../../user/common.nix {
      inherit config;
      inherit pkgs;
      inherit pkgs-stable;
      inherit pkgs-pinned;
      inherit lib;
      inherit inputs;
      name = "kirill";
      fullname = "Black Raven";
    })
  ];

  host.laptop = true;

  hardware.bluetooth.enable = true;
  services.printing.enable = true;
}
