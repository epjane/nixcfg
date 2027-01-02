{ inputs, self, ... }:
let
  stateVersion = "26.11";
  username = "user";
in
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs username; };

  modules = [
    ./configuration.nix
    ./hardware-configuration.nix

    # inputs.home-manager.nixosModules.home-manager

    {
      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = stateVersion;

      # home-manager = {
      #   useGlobalPkgs = true;
      #   useUserPackages = true;
      #   users.${username} = {
      #     imports = [ ./home.nix ];
      #     home.username = username;
      #     home.homeDirectory = "/home/${username}";
      #     home.stateVersion = stateVersion;
      #     programs.home-manager.enable = true;
      #   };
      # };

      # Store a copy of the config in /etc/current-nixcfg
      environment.etc."current-nixcfg".source = self;
    }
  ];
}
