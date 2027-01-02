{ user, stateVersion }:

{
  home-manager = {
    useGlobalPkgs = true;

    users.${user} = { config, lib, pkgs, ... }: {
      # Use Spotlight-compatible app bundles even with an older home.stateVersion.
      targets.darwin = {
        linkApps.enable = false;
        copyApps.enable = true;
      };

      home.activation.registerApps = lib.hm.dag.entryAfter [ "copyApps" ] ''
        apps=${lib.escapeShellArg "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}"}
        for app in "$apps/"*.app; do
          if [[ -d "$app" ]]; then
            run /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
          fi
        done
        run /usr/bin/mdimport "$apps"
      '';

      home = {
        inherit stateVersion;
        enableNixpkgsReleaseCheck = false;
        packages = [
          pkgs.mas
        ];
      };
    };
  };
}

