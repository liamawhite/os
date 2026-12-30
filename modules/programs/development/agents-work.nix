{ user, pkgs }:

{
  home-manager.users.${user}.home.packages = with pkgs; [
    antigravity-cli # agy
    claude-code
  ];
}
