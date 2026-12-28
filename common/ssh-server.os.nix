{ ... }:

{
  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open SSH port in the firewall.
  networking.firewall.allowedTCPPorts = [
    22 # ssh
  ];
}
