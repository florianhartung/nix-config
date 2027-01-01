{
  pkgs,
  inputs,
  ...
}:
{
  networking.hostName = "bilgewater";

  services = {
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "yes";
        PasswordAuthentication = true;
      };
    };
    minecraft-servers = {
      enable = true;
      eula = true;
      openFirewall = true;
      dataDir = "/var/lib/minecraft";
      servers.main = {
        enable = true;
        managementSystem = {
          tmux.enable = false;
          systemd-socket.enable = true;
        };
        jvmOpts = "-Xms1G -Xmx16G -Djava.net.preferIPv6Addresses=system";
        package = pkgs.neoforgeServers.neoforge-1_21_1;
        serverProperties = {
          server-port = 25565;
          server-ip = "::";
        };
      };
    };
  };

  impermanence = {
    enable = true;
    devPath = "/dev/sda2";
    files = [
      "/etc/machine-id"
    ];
    directories = [
      "/etc/nixos"
      "/etc/ssh"
      "/var/lib/minecraft"
      "/var/lib/nixos"
      "/var/log"
      "/root"
    ];
  };

  users.users.root = {
    openssh.authorizedKeys.keyFiles = [
      ./root.pub
    ];
    password = "root";
    packages = with pkgs; [
      helix
      zellij
      git
      direnv
    ];
  };

  nixpkgs = {
    overlays = [ inputs.nix-minecraft.overlay ];
    config.allowUnfree = true;
  };

  # Welcome to the corner of stuff that is never really touched :D
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers
    ./disko.nix
    ../../modules/nixos/proxmox-guest.nix
    ../../modules/nixos
  ];
  system.stateVersion = "26.05"; # NEVER CHANGE AFTER INITIAL INSTALLATION
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
