{ pkgs, inputs, pkgs-stable, ... }:
let
  sable-desktop = pkgs.writeShellScriptBin "sable-desktop" ''
    exec ${pkgs.nix}/bin/nix run 'git+https://git.sable.moe/SableClient/sable-next#sable-desktop' -- "$@"
  '';
in {
  home.packages = with pkgs; [
    ayugram-desktop
    obs-studio
    mpv
    obsidian
    pkgs-stable.qbittorrent
    libreoffice
    pear-desktop
    sable-desktop
    gcr_3
  ];
}
