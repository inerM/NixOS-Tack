{ project, sources, ... }:
{
  hosts.potato = project.nixosModules.potato;

  nixosModules.potato = {
    imports = [
      ./_hw.nix
      ./_boot.nix
      ./_locale.nix
      (sources.sops-nix + "/modules/sops")
    ] ++ (with project.nixosModules; [
      impermanence
      potato_dri
      ui
      services
      primaryuser
      sops
      apps
    ]);

    networking.hostName = "potato";
  };
}
