{ ... }:

{
  # Enable "experimental" features for flakes to work
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
