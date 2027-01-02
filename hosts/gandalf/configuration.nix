{
  pkgs,
  lib,
  inputs,
  self,
  ...
}:
{
  imports = [
    ../../common
  ];

  environment.systemPackages = with pkgs; [
  ];

  # Set Git commit hash for darwin-version.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # This doesn't replace the mac's built-in SSH server, it just manages the configuration
  services.openssh = {
    enable = true;

    # IMPORTANT: these go in prependConfig, NOT extraConfig.
    # sshd_config(5) is first-value-wins, and prependConfig (050-nix-darwin.conf)
    # loads before Apple's 100-macos.conf. extraConfig (100-nix-darwin.conf)
    # loads *after* it and would be ignored if macOS sets them.
    prependConfig = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
    '';
  };
}
