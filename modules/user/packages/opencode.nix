{ pkgs, ... }:
let
  opencode-fixed = pkgs.opencode.overrideAttrs (old: {
    node_modules = old.node_modules.overrideAttrs (_: {
      outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
    });
  });
in
{
  home.packages = [
    opencode-fixed
  ];

  xdg.configFile."opencode/opencode.json".text =
    builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";

      plugin = [
        "@slkiser/opencode-quota"
      ];
    };
}
