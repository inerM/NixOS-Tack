{ sources, ... }:
{
  nixosModules.nixsettings = { config, lib, ... }: {
    nix.nixPath = lib.mkDefault (
      [ "nixpkgs=${sources.nixpkgs}" ]
      ++ lib.optional config.nix.channel.enable "/nix/var/nix/profiles/per-user/root/channels"
    );
    system.nixos.revision = sources._meta.nixpkgs.rev;
    system.nixos.versionSuffix = ".${builtins.substring 0 7 sources._meta.nixpkgs.rev}";
    
    system.stateVersion = "26.05";

    nix.settings.auto-optimise-store = true;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    programs.tack.enable = true;

    nix.settings = {
      extra-substituters = [
#        "https://cache.manic.systems"
#       "https://umbriel.cachix.org"
        "https://noctalia.cachix.org"
      ];
    
      extra-trusted-public-keys = [
 #       "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };  

    # deletes old generations automatically
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
