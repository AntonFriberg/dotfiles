{
  description = "Home Manager Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-stable.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      # Git fetch avoids GitLab's anonymous API rate limit (HTTP 429).
      url = "git+https://gitlab.com/rycee/nur-expressions.git?dir=pkgs/firefox-addons&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    firefox-addons,
    home-manager,
    niri,
    nix-index-database,
    nixpkgs,
    dms,
    spicetify,
    sops-nix,
    stylix,
    ...
  }: let
    system = "x86_64-linux";
    pkgsConfig = {
      allowUnfree = true;
    };
    pkgs = import nixpkgs {
      inherit system;
      config = pkgsConfig;
      overlays = import ./overlays;
    };
    mkHome = {
      username ? "antonfr",
      extraModules ? [],
    }:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit firefox-addons;
          inherit nixpkgs;
          inherit spicetify;
          inherit username;
        };
        modules =
          [
            nix-index-database.homeModules.nix-index
            niri.homeModules.niri
            dms.homeModules.dank-material-shell
            dms.homeModules.niri
            spicetify.homeManagerModules.spicetify
            sops-nix.homeManagerModules.sops
            stylix.homeModules.stylix
            ./modules/secrets
            ./modules/home.nix
            ./modules/terminal
            ./modules/gui
          ]
          ++ extraModules;
      };
  in {
    formatter.${system} = pkgs.alejandra;

    checks.${system} = {
      formatting = pkgs.runCommand "check-alejandra-formatting" {} ''
        ${pkgs.alejandra}/bin/alejandra --check ${self}
        touch $out
      '';
      home-activation-work = self.homeConfigurations."antonfr".activationPackage;
      home-activation-personal = self.homeConfigurations."personal".activationPackage;
    };

    homeConfigurations = {
      # Default profile (work laptop)
      "antonfr" = mkHome {
        extraModules = [./hosts/work.nix];
      };
      # Personal machine profile (no Axis/work-specific config)
      "personal" = mkHome {
        extraModules = [./hosts/personal.nix];
      };
    };
  };
}
