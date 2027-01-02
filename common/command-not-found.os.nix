# Do not import from a darwin host - only for NixOS
# fix command-not-found for flakes
{ inputs, ... }: {
  imports = [ inputs.flake-programdb.nixosModules.flake-programdb ];

  flake-programdb.enable = true;
}
