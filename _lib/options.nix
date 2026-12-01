{ lib, ... }:
let
  inherit (lib) mkOption types;
  named = type: mkOption { type = types.lazyAttrsOf type; default = {}; };
in {
  options = {
    nixosModules = named types.deferredModule;
    hosts = named types.deferredModule;
    # jjui provides .apply. Kitty, Helix and Niri contribute importable modules.
    wrappersModules = named types.raw;
    packages = named types.package;
    devShells = named types.package;
    theme = named types.str;
    themeNoHash = named types.str;
    wallpaper = mkOption { type = types.path; };
  };
}
