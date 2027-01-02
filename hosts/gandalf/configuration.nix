{
  pkgs,
  lib,
  inputs,
  self,
  username,
  ...
}:
{
  nixpkgs.source = inputs.nixpkgs-unstable; # this machine only
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Used for backwards compatibility, please read `darwin-rebuild changelog` before changing
  system.stateVersion = 7;

  users.users."${username}".home = "/Users/${username}";

  environment.systemPackages = with pkgs; [
  ];

  # Necessary for using flakes on this system.
  nix.settings.experimental-features = "nix-command flakes";

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # This doesn't replace the mac's built-in SSH server, it just manages the configuration
  services.openssh = {
    enable = true;

    # IMPORTANT: these go in prependConfig, NOT extraConfig.
    # sshd_config(5) is first-value-wins, and this file (050) loads
    # before Apple's 100-macos.conf. extraConfig (100-nix-darwin.conf)
    # loads *after* it and would be ignored if macOS sets them.
    prependConfig = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
    '';
  };
}
