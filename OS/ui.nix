{ project, packagesFor, ... }:
{
  nixosModules.ui = { pkgs, ... }: {

    imports = with project.nixosModules; [ gtk fonts ly umbriel ];

  #  programs.umbriel.package = (packagesFor pkgs.stdenv.hostPlatform.system).desktop;
    environment.systemPackages = [
          (packagesFor pkgs.stdenv.hostPlatform.system).terminal
    ];
  };
}
