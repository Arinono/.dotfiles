{
  description = "Example nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-zig.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-age.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixpkgs-24.11-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    simple_http_server = {
      url = "github:arinono/simple-http-server";
      flake = true;
      inputs.nixpkgs.follows = "nixpkgs";
    };

    id-finals-companion = {
      url = "github:arinono/finals-flake";
      flake = true;
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # inputs.private-flakes.bins pkgs.system;
    # private_flakes = {
    #   url = "git+ssh://git@github.com/arinono/private-flakes.git";
    #   flake = true;
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    hyprland.url = "github:hyprwm/Hyprland";
    rose-pine-hyprcursor = {
      url = "github:ndom91/rose-pine-hyprcursor";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.hyprlang.follows = "hyprland/hyprlang";
    };
  };

  outputs = {
    nix-darwin,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    tools = import ./tools.nix inputs;
    inherit (tools) mkDarwin mkNixos mkHome;

    homeExtraModules = {
      lux = [
        ./darwin/modules/home/ghostty.nix
      ];
      viktor = [
        ./modules/home/modules/hyprland/default.nix
        ./modules/home/modules/hyprland/hypridle.nix
        ./modules/home/modules/ghostty.nix
      ];
      urgot = [
        ./modules/home/modules/hyprland/default.nix
        ./modules/home/modules/ghostty.nix
      ];
    };

    systems = ["aarch64-darwin" "x86_64-linux"];
    forAllSystems = fn: nixpkgs.lib.genAttrs systems (system: fn {pkgs = import nixpkgs {inherit system;};});

    aarch64DarwinPkgs = import nixpkgs {
      system = "aarch64-darwin";
    };
    darwinTools = import ./darwin/tools.nix {pkgs = aarch64DarwinPkgs;};

    mkMerge = inputs.nixpkgs.lib.lists.foldl' (
      a: b: inputs.nixpkgs.lib.attrsets.recursiveUpdate a b
    ) {};
  in
    mkMerge [
      (mkDarwin {
        hostname = "lux";
        system = "aarch64-darwin";
        nixpkgsVersion = nixpkgs;
        extraModules = [];
        extraHomeManagerModules = [
          ./darwin/modules/home/ghostty.nix
        ];
        signingKey = "/Users/arinono/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/PublicKeys/5c7936010b8d6945a446ab9826aea8fe.pub";
      })
      (mkNixos {
        hostname = "viktor";
        system = "x86_64-linux";
        nixpkgsVersion = nixpkgs;
        extraModules = [
          ./modules/tailscale.nix
          ./machines/viktor/tailscale.nix
          ./modules/hyprland.nix
          ./modules/steam.nix
          ./modules/webhid.nix
        ];
        extraHomeManagerModules = [
          ./modules/home/modules/hyprland/default.nix
          ./modules/home/modules/hyprland/hypridle.nix
          ./modules/home/modules/ghostty.nix
        ];
      })
      (mkNixos {
        hostname = "urgot";
        system = "x86_64-linux";
        nixpkgsVersion = nixpkgs;
        extraModules = [
          ./modules/tailscale.nix
          ./machines/urgot/tailscale.nix
          ./modules/hyprland.nix
          ./modules/steam.nix
          ./modules/webhid.nix
        ];
        extraHomeManagerModules = [
          ./modules/home/modules/hyprland/default.nix
          ./modules/home/modules/ghostty.nix
        ];
      })
      (let
        homeConfigurations = {
          "arinono@lux" = mkHome {
            hostname = "lux";
            system = "aarch64-darwin";
            isDarwin = true;
            extraModules = homeExtraModules.lux;
          };
          "arinono@viktor" = mkHome {
            hostname = "viktor";
            system = "x86_64-linux";
            isDarwin = false;
            extraModules = homeExtraModules.viktor;
          };
          "arinono@urgot" = mkHome {
            hostname = "urgot";
            system = "x86_64-linux";
            isDarwin = false;
            extraModules = homeExtraModules.urgot;
          };
        };
      in {
        inherit homeConfigurations;

        packages =
          nixpkgs.lib.recursiveUpdate
          (forAllSystems ({pkgs}: {
            age-plugin-tpm = pkgs.callPackage ./pkgs/age-plugin-tpm {};
          }))
          {
            aarch64-darwin = {
              inherit (darwinTools) installBrew setHostname raycastQuicklinks;
              home-lux = homeConfigurations."arinono@lux".activationPackage;
              home-files-lux = homeConfigurations."arinono@lux".files;
            };
            x86_64-linux = {
              home = homeConfigurations."arinono@viktor".activationPackage;
              home-files = homeConfigurations."arinono@viktor".files;
              home-urgot = homeConfigurations."arinono@urgot".activationPackage;
              home-files-urgot = homeConfigurations."arinono@urgot".files;
            };
          };
        overlays.default = final: prev: {
          age-plugin-tpm = final.callPackage ./pkgs/age-plugin-tpm {};
        };
        formatter = forAllSystems ({pkgs}: pkgs.alejandra);
      })
    ];
}
