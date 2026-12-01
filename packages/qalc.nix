{ pkgs, wrapperLib, ... }:
{
  packages.qalc = wrapperLib.wrapPackage {
    inherit pkgs;
    package = pkgs.libqalculate;
    flags = {
    };
    appendFlag = [
      "-s"
      "autocalc"
      "-s"
      "decimal comma off"
    ];
  };
}
