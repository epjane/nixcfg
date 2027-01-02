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
        # stateVersion determines the NixOS release from which the default
        # settings for stateful data, like file locations and database versions
        # on your system were taken. It‘s perfectly fine and recommended to leave
        # this value at the release version of the first install of this system.
        # Before changing this value read the documentation for this option
        # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
        # keep the value from initial install, even though nixpkgs has been upgraded
        f12 =
          let
            stateVersion = "26.11";
            username = "user";
          in
          nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit username repoDir; };
            modules = [
              { system.stateVersion = stateVersion; }
              ./hosts/f12/configuration.nix
              ./hosts/f12/hardware-configuration.nix
              {
                nixpkgs.overlays = [
                  nix-vscode-extensions.overlays.default

                  (final: prev: {
                    eddie = prev.eddie.overrideAttrs (old: {
                      postFixup = (old.postFixup or "") + ''
                        cp -L ${final.mono}/bin/mono $out/lib/eddie-ui/mono
                        chmod +x $out/lib/eddie-ui/mono

                        substituteInPlace $out/bin/eddie-ui --replace-fail \
                          '${final.mono}/bin/mono' "$out/lib/eddie-ui/mono"
                      '';
                    });
                  })
                ];
              }
              home-manager.nixosModules.home-manager
              {
                home-manager.extraSpecialArgs = { inherit username repoDir; };
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                nixpkgs.overlays = [
                  (final: prev: {
                    filmulator = inputs.filmulator.packages.${prev.stdenv.hostPlatform.system}.default;
                  })
                ];
                home-manager.users.${username} = {
                  imports = [ ./hosts/f12/home.nix ];
                  home.stateVersion = stateVersion;
                };
              }
              nixos-hardware.nixosModules.framework-12-13th-gen-intel
              musnix.nixosModules.musnix
              flake-programdb.nixosModules.flake-programdb
              { flake-programdb.enable = true; } # fix command-not-found for flakes
            ];
          };
        refuzer =
          let
            stateVersion = "26.11";
            username = "user";
          in
          nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit username repoDir; };
            modules = [
              { system.stateVersion = stateVersion; }
              ./hosts/refuzer/configuration.nix
              ./hosts/refuzer/hardware-configuration.nix
              # home-manager.nixosModules.home-manager
              # {
              #   home-manager.extraSpecialArgs = { inherit username repoDir; };
              #   home-manager.useGlobalPkgs = true;
              #   home-manager.useUserPackages = true;
              #   home-manager.users.${username} = {
              #     imports = [ ./hosts/refuzer/home.nix ];
              #     home.stateVersion = stateVersion;
              #   };
              # }
            ];
          };
      };

      darwinConfigurations = {
        gandalf =
          let
            username = "gandalf";
          in
          nix-darwin.lib.darwinSystem {
            specialArgs = { inherit inputs self username; };
            modules = [
              ./hosts/gandalf/configuration.nix
              home-manager-unstable.darwinModules.home-manager
              {
                home-manager.extraSpecialArgs = { inherit inputs username; };
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.backupFileExtension = "backup";
                home-manager.users.${username} = ./hosts/gandalf/home.nix;
              }
            ];
          };
      };
    };
}
