{
  config,
  pkgs,
  pkgs-2505,
  pkgs-unstable,
  ...
}:
{
  programs = {
    # keep-sorted start
    alacritty = {
      enableWithOpinionatedConfig = true;
      mutableAndReproducibleSettings = true;
    };
    bat = {
      enable = true;
      config.pager = "ov --quit-if-one-screen";
    };
    firefox = {
      enableWithOpinionatedConfig = true;
      mutableAndReproducibleSettings = true;
    };
    fish.enableWithOpinionatedConfig = true;
    git = {
      enableWithOpinionatedConfig = true;
      settings.user = {
        name = "Florian Hartung";
        email = "60144801+florianhartung@users.noreply.github.com";
      };
    };
    gram = {
      enableWithOpinionatedConfig = true;
      mutableAndReproducibleConfigs = true;
    };
    ov = {
      enableWithOpinionatedConfig = true;
      package = pkgs-unstable.ov;
    };
    qalculate = {
      enable = true;
      settings = {
        Mode = {
          calculate_as_you_type = 1;
        };
      };
    };
    ssh.enableWithOpinionatedConfig = true;
    # keep-sorted end
  };

  # TODO: merge into programs
  modules = {
    # keep-sorted start
    discord.enable = true;
    fonts.enable = true;
    gde-stuff = {
      enable = true;
      mouse-speed = 0.58;
    };
    vscodium.enable = true;
    # keep-sorted end
  };

  home.packages = with pkgs; [
    # terminal
    # keep-sorted start
    broot
    btop
    unzip
    wl-clipboard
    # keep-sorted end

    # programs
    # keep-sorted start by_regex=(?-s)(?:pkgs.*?\.)?(.*)
    # pkgs-2505.citrix_workspace
    element-desktop
    jabref
    kdePackages.okular
    keepassxc
    nix-search
    pkgs-unstable.obsidian
    openconnect
    prismlauncher
    pkgs-unstable.protonmail-desktop
    quickemu
    rssguard
    spotify
    steam
    vlc
    yubioath-flutter
    pkgs-unstable.zulip # electron is insecure on stable (version is EOL)
    # keep-sorted end
  ];
  home.shellAliases = {
    "s" = "nix-search";
  };

  services = {
    # keep-sorted start
    easyeffects.enable = true;
    gpg-agent = {
      enable = true;
      enableSshSupport = true;
      pinentry.package = pkgs.pinentry-gnome3;
    };
    protonmail-bridge.enable = true;
    # keep-sorted end
  };

  # This is the directory where those diffs of mutable dotfiles will go, before
  # they are overwritten during home activation.
  mutableReproducibleConfig.backupDirectoryForDiffs = "${config.xdg.configHome}/home-manager/modules/home/backup-diffs/";

  # Welcome to the corner of stuff that is never really touched :D
  imports = [ ../modules/home ];
  home = {
    username = "flo";
    homeDirectory = "/home/flo";
    stateVersion = "25.05"; # Do not ever change this!
  };
}
