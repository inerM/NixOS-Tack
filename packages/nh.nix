{ pkgs, wrapperLib, ... }:
{
  packages.nh = wrapperLib.wrapPackage {
    inherit pkgs;
    package = pkgs.nh;
  };
}
