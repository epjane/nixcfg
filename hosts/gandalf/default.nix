{ inputs, self, ... }:
let
  username = "gandalf";
in
inputs.nix-darwin.lib.darwinSystem {
  specialArgs = { inherit inputs self username; };

  modules = [
    ./configuration.nix
    inputs.home-manager-unstable.darwinModules.home-manager

    {
      nixpkgs.source = inputs.nixpkgs-unstable; # use unstable for this machine only
      nixpkgs.hostPlatform = "aarch64-darwin";

      # Used for backwards compatibility, please read `darwin-rebuild changelog` before changing
      system.stateVersion = 7; # darwin uses a single number instead of conventional YY.MM

      users.users."${username}".home = "/Users/${username}";

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        users.${username} = {
          imports = [ ./home.nix ];
          home.username = username;
          home.homeDirectory = "/Users/${username}";
          home.stateVersion = "27.05";
          programs.home-manager.enable = true;
        };
      };

      # Store a copy of the config in /etc/current-nixcfg
      environment.etc."current-nixcfg".source = self;
    }
  ];
}
