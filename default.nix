{ system ? builtins.currentSystem }:
let
  sources = import ./.tack;
  lib = import (sources.nixpkgs + "/lib");

  # The host supplies pkgs to each wrapper. Its module evaluator has a separate pin.
  wrapperLib = import (sources.wrappers + "/lib") {
    lib = import (sources.wrappers-nixpkgs + "/lib");
  };
  wrappers = builtins.mapAttrs (_: module: (wrapperLib.evalModule module).config)
    wrapperLib.wrapperModules;

  discover = dir: lib.concatLists (lib.mapAttrsToList (name: kind:
    let path = dir + "/${name}"; in
    if lib.hasPrefix "." name || lib.hasPrefix "_" name then []
    else if kind == "directory" then discover path
    else lib.optional (kind == "regular" && lib.hasSuffix ".nix" name && path != ./default.nix) path
  ) (builtins.readDir dir));

  modules = [ ./_lib/options.nix ] ++ discover ./.;
  projects = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (target:
    let
      project = (lib.evalModules {
        inherit modules;
        specialArgs = {
          inherit sources wrapperLib wrappers project packagesFor;
          pkgs = import sources.nixpkgs { system = target; config = {}; overlays = []; };
        };
      }).config;
    in project);
  packagesFor = target: projects.${target}.packages;
  current = projects.${system};
in {
  inherit (current) packages devShells nixosModules wrappersModules theme themeNoHash wallpaper;
  nixosConfigurations = builtins.mapAttrs (_: hostModule:
    import (sources.nixpkgs + "/nixos/lib/eval-config.nix") {
      system = null; # Each host's hardware module selects nixpkgs.hostPlatform.
      modules = [ hostModule ];
    }
  ) current.hosts;
}
