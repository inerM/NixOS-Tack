{ project, ... }:
{
    nixosModules.impermanence = {
        imports = [
         project.nixosModules.fs
         project.nixosModules.preservation
       ];
    };
}
