{
  description = "nixos & home-manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-2505.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # for devshell
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # for NixOS
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "";
        home-manager.follows = "";
      };
    };
    programsdb = {
      url = "github:wamserma/flake-programs-sqlite";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hytale-server-nix = {
      url = "github:kaolin/hytale-server-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # for home manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mutable-reproducible-config = {
      url = "github:florianhartung/mutable-reproducible-config";
      # url = "path:/home/flo/git/florianhartung/mutable-reproducible-config";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        devshell.follows = "";
        treefmt-nix.follows = "";
      };
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-2505,
      nixpkgs-unstable,
      home-manager,
      devshell,
      treefmt-nix,
      mutable-reproducible-config,
      disko,
      impermanence,
      nix-minecraft,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      project-lib = import ./lib lib;

      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ devshell.overlays.default
        nix-minecraft.overlays.default ];
        config.allowUnfree = true;
      };
      pkgs-2505 = import nixpkgs-2505 {
        inherit system;
        config.allowUnfree = true;
      };
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      treefmtEval = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;
    in
    {
      nixosConfigurations = {
        desktop = lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/desktop/configuration.nix
            impermanence.nixosModules.default
          ];
          specialArgs = { inherit inputs; };
        };

        proxmox-template = lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.default
            ./hosts/proxmox-template/configuration.nix
          ];
        };
        homelab-services = lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.default
            inputs.hytale-server-nix.nixosModules.default
            ./hosts/homelab-services/configuration.nix
          ];
        };
        bilgewater = lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.default
            nix-minecraft.nixosModules.minecraft-servers
            ./hosts/bilgewater/configuration.nix
          ];
        };
      };
      homeConfigurations = {
        "flo" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./users/flo.nix
            mutable-reproducible-config.homeModules.default
          ];
          extraSpecialArgs = {
            inherit
              inputs
              pkgs-2505
              pkgs-unstable
              project-lib
              ;
          };
        };
        "hart_fo" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [ ./users/work.nix ];
          extraSpecialArgs = { inherit inputs pkgs-unstable project-lib; };
        };
      };

      devShells.${system}.default = (
        pkgs.devshell.mkShell {
          name = "dev";

          packages = with pkgs; [
            nixd # Nix LSP
          ];

          imports = [ "${devshell}/extra/git/hooks.nix" ];

          git.hooks = {
            enable = true;
            pre-commit.text = "nix flake check";
          };
        }
      );

      formatter.${system} = treefmtEval.config.build.wrapper;

      checks.${system} = {
        formatting = treefmtEval.config.build.check self;
      };
    };
}
