{ project, packagesFor, ... }:
{
  nixosModules.ui = { pkgs, ... }: {
    imports = with project.nixosModules; [ gtk fonts ly umbriel ];
    programs.niri.enable = true;
    programs.niri.package = (packagesFor pkgs.stdenv.hostPlatform.system).desktop;
    environment.systemPackages = [
          (packagesFor pkgs.stdenv.hostPlatform.system).terminal
    ];
  };
}
