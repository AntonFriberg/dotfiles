{
  description = "Home Manager Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri.url = "github:sodiboo/niri-flake";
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
    nixpkgs-stable,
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
    pkgs-stable = import nixpkgs-stable {
      inherit system;
      config = pkgsConfig;
    };
  in {
    formatter.${system} = pkgs.alejandra;

    checks.${system} = {
      formatting = pkgs.runCommand "check-alejandra-formatting" {} ''
        ${pkgs.alejandra}/bin/alejandra --check ${self}
        touch $out
      '';
      home-activation = self.homeConfigurations."antonfr".activationPackage;
    };

    homeConfigurations."antonfr" = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = {
        inherit firefox-addons;
        inherit nixpkgs;
        inherit spicetify;
        inherit pkgs-stable;
      };
      # Useful stuff for managing modules between hosts
      # https://nixos-and-flakes.thiscute.world/nixos-with-flakes/modularize-the-configuration
      modules = [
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
        ./modules/work
      ];
    };
  };
}
