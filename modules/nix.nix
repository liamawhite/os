{ user, pkgs, buildId }:

{
  ids.gids.nixblb = buildId;
  nix = {
    enable = true;
    package = pkgs.nixVersions.latest;
    settings = {
      trusted-users = [ "@admin" "${user}" ];
      experimental-features = [ "nix-command" "flakes" ];
      download-buffer-size = 524288000; # 500 MiB
    };

    gc = {
      automatic = true;
      interval = { Weekday = 0; Hour = 2; Minute = 0; };
      options = "--delete-older-than 14d";
    };
  };

  home-manager.users.${user} = {
    launchd.agents.nix-gc = {
      enable = true;
      config = {
        ProgramArguments = [
          "${pkgs.nixVersions.latest}/bin/nix-collect-garbage"
          "--delete-older-than"
          "14d"
        ];
        StartCalendarInterval = { Weekday = 0; Hour = 1; Minute = 0; };
      };
    };
  };
}
