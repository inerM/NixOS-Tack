{ pkgs, ... }:
let
  mk = name: dir: pkgs.stdenvNoCC.mkDerivation {
    inherit name;
    src = dir;
    dontUnpack = true;
    installPhase = ''
      mkdir -p $out/share/fonts/truetype $out/share/fonts/opentype
      cp $src/*.ttf $out/share/fonts/truetype/ 2>/dev/null || true
      cp $src/*.otf $out/share/fonts/opentype/ 2>/dev/null || true
    '';
  };
in {
  packages.sf-pro  = mk "sf-pro"  ../assets/fonts/sf-pro;
  packages.sf-mono = mk "sf-mono" ../assets/fonts/sf-mono;
}
