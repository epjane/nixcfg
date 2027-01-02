{
  description = "NixOS System Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager-unstable = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    filmulator = {
      url = "git+https://codeberg.org/epjane/nix-filmulator";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-programdb.url = "github:tejing1/flake-programdb";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      nix-darwin,
      home-manager-unstable,
      home-manager,
      nixos-hardware,
      musnix,
      flake-programdb,
      nix-vscode-extensions,
      filmulator,
      ...
    }:
    let
      repoDir = "/home/user/git/epjane/nixcfg";
    in
    {
      nixosConfigurations = {
        f12 = import ./hosts/f12 { inherit inputs repoDir; };
        refuzer = import ./hosts/refuzer { inherit inputs; };
      };

      darwinConfigurations = {
        gandalf = import ./hosts/gandalf { inherit inputs self; };
      };
    };
}
