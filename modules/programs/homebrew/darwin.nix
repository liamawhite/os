{ config, nix-homebrew, ... }:
{
  imports = [ nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
    # Adopt Homebrew installed outside Nix on existing machines.
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    onActivation = {
      # Automatically uninstalls (zaps) everything not listed in the generated Brewfile.
      cleanup = "zap";
    };
  };
}
