{ user, pkgs, buildId }:

let
  nix = pkgs.nixVersions.latest;
  systemGc = pkgs.writeShellScript "nix-gc-system" ''
    set -euo pipefail

    # Keep the current generation and one rollback for each system profile.
    for profile in /nix/var/nix/profiles/system /nix/var/nix/profiles/per-user/root/profile; do
      if [[ -L "$profile" && -e "$profile" ]]; then
        ${nix}/bin/nix-env --profile "$profile" --delete-generations +2
      fi
    done

    ${nix}/bin/nix-store --gc
  '';
in
{
  ids.gids.nixblb = buildId;
  nix = {
    enable = true;
    package = nix;
    settings = {
      trusted-users = [ "@admin" "${user}" ];
      experimental-features = [ "nix-command" "flakes" ];
      download-buffer-size = 524288000; # 500 MiB
    };

    gc = {
      automatic = true;
      interval = { Weekday = 0; Hour = 2; Minute = 0; };
    };
  };

  launchd.daemons.nix-gc.command = pkgs.lib.mkForce "${systemGc}";

  home-manager.users.${user} = { config, ... }:
    let
      userGc = pkgs.writeShellScript "nix-gc-user" ''
        set -euo pipefail

        # Prune live profiles, not the numbered generation links themselves.
        for profilesDir in ${pkgs.lib.escapeShellArgs [
          "${config.xdg.stateHome}/nix/profiles"
          "/nix/var/nix/profiles/per-user/${user}"
        ]}; do
          [[ -d "$profilesDir" ]] || continue
          for profile in "$profilesDir/"*; do
            [[ -L "$profile" && -e "$profile" ]] || continue
            case "$profile" in
              *-link) continue ;;
            esac
            ${nix}/bin/nix-env --profile "$profile" --delete-generations +2
          done
        done

        ${nix}/bin/nix-store --gc
      '';
    in
    {
      launchd.agents.nix-gc = {
        enable = true;
        config = {
          ProgramArguments = [ "${userGc}" ];
          StartCalendarInterval = { Weekday = 0; Hour = 1; Minute = 0; };
        };
      };
    };
}
