{ lib, project, ... }:
{
  nixosModules.services.imports = lib.attrValues
    (lib.filterAttrs (name: _: lib.hasSuffix "-service" name) project.nixosModules);
}
