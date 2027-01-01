{ lib, pkgs, inputs, ... }: {
  networking.hostName = "bilgewater";

  services = {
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
        jvmOpts = "-Xms1G -Xmx16G -Djava.net.preferIPv4Addresses=yes";
        package = pkgs.neoforgeServers.neoforge-1_21_1;
        serverProperties = {
          server-port = 25565;
          server-ip = "::";
        };
      };
    };
    openssh = {
      enable = true;
      hostKeys = [
        {
          bits = 4096;
          path = "/etc/ssh/ssh_host_rsa_key";
          type = "rsa";
        }
      ];
      allowSFTP = true;
      sftpFlags = [ ]; # TODO
      ports = [ 30736 ]; # random
      passwordAuthentication = false;
      challengeResponseAuthentication = false;
      settings = {
        AllowAgentForwarding = "no";
        AllowStreamLocalForwarding = "no";
        AllowTcpForwarding = "yes";
        AuthenticationMethods = "publickey";
        KbdInteractiveAuthentication = false;
        MaxAuthTries = 3;
        PasswordAuthentication = false;
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
        PermitRootLogin = "without-password"; # TODO disable
        X11Forwarding = false;
      };
    };
  };

  impermanence = {
    enable = true;
    devPath = "/dev/sda2";
    files = [ "/etc/machine-id" ];
    directories = [
      "/etc/nixos"
      "/etc/ssh"
      "/var/lib/minecraft"
      "/var/lib/nixos"
      "/var/log"
      "/root"
    ];
  };

  users.users = {
    minecraft-admin = {
      isNormalUser = true;
      group = "minecraft-admin";
      openssh.authorizedKeys.keyFiles = [
        ./mcuser.pub
        ./mcuser-testing.pub
      ];
    };

    root = {
      openssh.authorizedKeys.keyFiles = [ ./root.pub ];
      hashedPasswordFile = "/persist/passwords/root";
      packages = with pkgs; [
        helix
        zellij
        git
        direnv
      ];
    };
  };
  users.groups.minecraft-admin = {};

  # Hardening


  boot.blacklistedKernelModules = [

    # Obscure network protocols
    "ax25"
    "netrom"
    "rose"
    # Old or rare or insufficiently audited filesystems
    "adfs"
    "affs"
    "bfs"
    "befs"
    "cramfs"
    "efs"
    "erofs"
    "exofs"
    "freevxfs"
    "f2fs"
    "hfs"
    "hpfs"
    "jfs"
    "minix"
    "nilfs2"
    "ntfs"
    "omfs"
    "qnx4"
    "qnx6"
    "sysv"
    "ufs"
  ];
  security = {
    protectKernelImage = true;
    forcePageTableIsolation = true;
    # lockKernelModules = false; # TODO requires all kernelModules to be listed explicitly
    sudo.enable = false;
  };
  nix.settings.allowed-users = [ "root" ];
  environment.memoryAllocator.provider = "scudo";
  environment.variables.SCUDO_OPTIONS = "zero_contents=true";
  environment.defaultPackages = lib.mkForce [];

  boot.kernelParams = [
    # Don't merge slabs
    "slab_nomerge"
    # Overwrite free'd pages
    "page_poison=1"
    # Enable page allocator randomization
    "page_alloc.shuffle=1"
    # Disable debugfs
    "debugfs=off"
  ];
  networking.firewall.enable = true;

  # Welcome to the corner of stuff that is never really touched :D
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers
    ./disko.nix
    ../../modules/nixos/proxmox-guest.nix
    ../../modules/nixos
  ];
  nixpkgs = {
    overlays = [ inputs.nix-minecraft.overlay ];
    config.allowUnfree = true;
  };
  system.stateVersion = "26.05"; # NEVER CHANGE AFTER INITIAL INSTALLATION
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
