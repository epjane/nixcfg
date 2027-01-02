{
  inputs,
  self,
  repoDir,
  ...
}:
let
  # stateVersion determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # keep the value from initial install, even though nixpkgs has been upgraded
  # or, verify that changing it doesn't disrupt anything (see README)
  stateVersion = "26.11";
  username = "user";
in
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs username; };

  modules = [
    ./configuration.nix
    ./hardware-configuration.nix

    inputs.home-manager.nixosModules.home-manager

    {
      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = stateVersion;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = { inherit repoDir; };
        users.${username} = {
          imports = [ ./home.nix ];
          home.username = username;
          home.homeDirectory = "/home/${username}";
          home.stateVersion = stateVersion;
          programs.home-manager.enable = true;
        };
      };

      # Store a copy of the config in /etc/current-nixcfg
      environment.etc."current-nixcfg".source = self;
    }
  ];
}
