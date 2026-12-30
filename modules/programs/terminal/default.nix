{ user, pkgs, enableWezterm ? true, ... }:

{
  home-manager.users.${user} = { ... }: {
    home.packages = with pkgs; [
      bash-completion
      bat
      bottom
      btop
      coreutils
      cht-sh
      dust
      eza
      fd
      ffmpeg
      git-crypt
      htop
      iftop
      jq
      yq-go
      flock
      fzf
      gh
      jira-cli-go
      git-remote-gcrypt
      gnupg
      grpcurl
      inetutils
      moreutils
      nmap
      openssh
      ripgrep
      starship
      tmux
      tree
      unrar
      unzip
      watch
      wget
      worktree
      workstreams
      yt-dlp
      zip
      zoxide
    ] ++ pkgs.lib.optional enableWezterm wezterm;

    programs.git = {
      enable = true;
      ignores = [ "*.swp" ".DS_Store" ];
      signing.format = "openpgp";
      lfs = {
        enable = true;
      };
      settings = {
        user.name = "Liam White";
        init.defaultBranch = "main";
        pull.rebase = true;
        rebase.autoStash = true;
        push.autoSetupRemote = true;
        gcrypt.gpg-args = "--use-agent";
        core = {
          editor = "nvim";
        };
        url = {
          "ssh://git@github.com/" = {
            insteadOf = "https://github.com/";
          };
        };
      };
    };

    programs.difftastic = {
      enable = true;
      git.enable = true;
      options = {
        background = "dark";
      };
    };

    programs.gpg = {
      enable = true;
      settings = {
        default-key = "A180F839D002DDB8520C128DE1B2B65F25D58D34";
      };
    };
  };
}

