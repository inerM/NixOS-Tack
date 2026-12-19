{ pkgs, lib, project, wrapperLib, wrappers, ... }:
{
  # Niri launches the terminal, which starts the complete Fish environment.
#  packages.desktop = wrappers.umbriel.wrap {
 #   inherit pkgs;
  #  imports = [project.wrappersModules.umbriel];
   # terminal = lib.getExe project.packages.terminal;
   # env = {
    #  EDITOR = lib.getExe project.packages.helix;
   # };
 # };

  packages.terminal =
    (wrappers.kitty.apply {
      inherit pkgs;
      imports = [project.wrappersModules.kitty];
      shell = lib.getExe project.packages.environment;
    }).wrapper;

  packages.environment = wrapperLib.wrapPackage {
    inherit pkgs;
    package = project.packages.fish;
    runtimePkgs = [
	      pkgs.alejandra
      # other
      pkgs.tree
      pkgs.unzip
      pkgs.zip
      pkgs.p7zip
      pkgs.fzf
      pkgs.btop
      pkgs.eza
      pkgs.fd
      pkgs.zoxide
      pkgs.ripgrep
      pkgs.ffmpeg
      pkgs.lazygit
	
      # wrapped
      project.packages.fastfetch
      project.packages.nh
      project.packages.helix
	      project.packages.qalc
	      project.packages.jujutsu
	      project.packages.jjui
    ];
    env = {
      EDITOR = lib.getExe project.packages.helix;
    };
  };
}
