{
  homebrew = {
    enable = true;
    onActivation = {
      # Automatically uninstalls (zaps) everything not listed in the generated Brewfile.
      #
      # Workaround: nix-darwin turns cleanup = "zap" into `--zap --force-cleanup`, but
      # Homebrew 5.1.0 removed `--force-cleanup` from `brew bundle` ("invalid option"),
      # which aborts activation. Pass the current `--cleanup --zap` ourselves instead.
      # Remove when nix-darwin emits `--cleanup` itself: set cleanup = "zap" again, drop
      # extraFlags, and confirm `brew bundle` runs during activation without the error.
      cleanup = "none";
      extraFlags = [ "--cleanup" "--zap" ];
    };
  };
}
