{ pkgs, sources, ... }:
let
  pin = {
    x86_64-linux = "tack-amd64";
    aarch64-linux = "tack-arm64";
  }.${pkgs.stdenv.hostPlatform.system};
in {
  packages.tack = pkgs.stdenvNoCC.mkDerivation {
    pname = "tack";
    version = pkgs.lib.removePrefix "v" (baseNameOf (dirOf sources._meta.${pin}.url));
    src = sources.${pin};
    dontUnpack = true;
    strictDeps = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.zstd pkgs.stdenv.cc.cc.lib ];
    installPhase = ''
      install -Dm755 "$src" "$out/bin/tack"
    '';
    meta.mainProgram = "tack";
  };
}
