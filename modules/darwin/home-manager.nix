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

      # mac-app-util launchers retain old store paths after package upgrades.
      # Remove them only after Home Manager has installed the replacement apps.
      home.activation.removeLegacyAppTrampolines = lib.hm.dag.entryAfter [ "copyApps" ] ''
        legacyApps=${lib.escapeShellArg "${config.home.homeDirectory}/Applications/Home Manager Trampolines"}
        if [[ -d "$legacyApps" && ! -L "$legacyApps" ]]; then
          run rm -r -- "$legacyApps"
        fi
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

