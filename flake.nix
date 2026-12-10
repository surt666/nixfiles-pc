{

  description = "my flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # rust-overlay.url = "github:oxalica/rust-overlay";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-alien.url = "github:thiagokokada/nix-alien";
    nix-alien.inputs.nixpkgs.follows = "nixpkgs";
    # master for rainbow brackets (not in 25.07.1)
    helix.url = "github:helix-editor/helix";
    # TRYX Panorama cooler display; flake only on development until after 2.5.3
    tryx.url = "github:DXVSI/Tryx-Linux-GUI/development";
    claude-desktop.url = "github:k3d3/claude-desktop-linux-flake";
    claude-desktop.inputs.nixpkgs.follows = "nixpkgs";
    tryx.inputs.nixpkgs.follows = "nixpkgs";
    bend.url = "github:bendlang/bend";
    bend.inputs.nixpkgs.follows = "nixpkgs";
    # Rust -> Lean verification; also provides the matching charon
    aeneas.url = "github:AeneasVerif/aeneas";
  };

  outputs = { self, nixpkgs, home-manager, nix-alien, ... } @ inputs:
    let
      user = "sla";
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      # This is where we sync the versions
      # kernelPackages = pkgs.linuxPackages_latest;
      # nvidiaPackage = kernelPackages.nvidiaPackages.stable;
    in {
      nixosConfigurations = {
        nixos = lib.nixosSystem {
          inherit system;
          specialArgs = { inherit user inputs ; }; #kernelPackages nvidiaPackage
          modules = [
            {
              nixpkgs.config.allowUnfree = true;
              nixpkgs.overlays = [
                inputs.tryx.overlays.default
                # rust-overlay.overlays.default
                # Fix aws-sam-cli: skip tests and runtime dep checks
                (final: prev: {
                  aws-sam-cli = prev.aws-sam-cli.overridePythonAttrs (old: {
                    doCheck = false;
                    dontCheckRuntimeDeps = true;
                  });
                })
              ];
            }
            ./configuration.nix
            # ({ pkgs, ... }: {
            # environment.systemPackages = [ pkgs.rust-bin.stable.latest.default ];
            # })
            {
              programs.hyprland = {
                enable = true;
                xwayland = {
                  enable = true;
                };
              };
            }
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = {inherit user inputs;};
              home-manager.users.${user} = import ./home.nix;
            }
          ];
        };
      };
    };
}
