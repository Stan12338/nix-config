{
  description = "NixOS flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url="github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # zen-browser.url = "github:youwen5/zen-browser-flake";
    # zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    bedrock-on-linux = {
      url = "github:Wyze3306/BedrockOnLinux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hyprland = {
    #   url = "github:hyprwm/Hyprland";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    nixcord.url = "github:FlameFlag/nixcord";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    lazyvim.url = "github:pfassina/lazyvim-nix";
    ani-cli-src = {
      url = "github:pystardust/ani-cli";
      flake = false;
    };
    # mangowm = {
    #   url = "github:mangowm/mango";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      zen-browser,
      quickshell,
      spicetify-nix,
      nixcord,
      nix-flatpak,
      lazyvim,
      # mangowm,
      bedrock-on-linux,
      lanzaboote,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.alejandra;

      nixosConfigurations = {
        stan-pc = nixpkgs.lib.nixosSystem {
          system = system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/stan-pc/configuration.nix
            home-manager.nixosModules.home-manager
            nix-flatpak.nixosModules.nix-flatpak
            lanzaboote.nixosModules.lanzaboote
            # mangowm.nixosModules.mango
            {
              nixpkgs.overlays = [
                (import ./modules/pkgs/ani-cli.nix inputs)
              ];
            }

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.stan = import ./hosts/stan-pc/home.nix;
                backupFileExtension = "backup";
              };

              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
        };
        stan-laptop = nixpkgs.lib.nixosSystem {
          system = system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/stan-laptop/configuration.nix
            home-manager.nixosModules.home-manager
            nix-flatpak.nixosModules.nix-flatpak
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.stan = import ./hosts/stan-laptop/home.nix;
                backupFileExtension = "backup";
              };

              home-manager.extraSpecialArgs = { inherit inputs; };
            }
          ];
        };
      };
    };
}
