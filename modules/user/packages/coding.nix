{ pkgs, ... }:
{
  imports = [
    ./opencode.nix
  ];
  home.packages = with pkgs; [
    android-studio
    lazygit
    git
    tree
    postgresql
    dbgate
  ];
}
