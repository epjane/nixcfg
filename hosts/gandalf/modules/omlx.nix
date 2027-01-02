{ lib, username, ... }:

let
  omlx = "/opt/homebrew/bin/omlx";
  gpuWiredLimitMb = 188000;

  # Passed to omlx through `env`, *not* via launchd's EnvironmentVariables
  # (sudo's env_reset would throw those away anyway).
  omlxPath = lib.concatStringsSep ":" [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "/run/current-system/sw/bin"
    "/nix/var/nix/profiles/default/bin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
in
{
  launchd.daemons.omlx = {
    # Runs as root (launchd system domain), raises the GPU wired limit, then drops to normal user
    script = ''
      set -uo pipefail

      /usr/sbin/sysctl iogpu.wired_limit_mb=${toString gpuWiredLimitMb}

      exec /usr/bin/sudo -n -u ${username} -- /usr/bin/env \
        HOME=/Users/${username} \
        USER=${username} \
        LOGNAME=${username} \
        PATH=${omlxPath} \
        ${omlx} start
    '';

    serviceConfig = {
      Label = "local.omlx";
      WorkingDirectory = "/Users/${username}";
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 30;
      ExitTimeOut = 30;
      StandardOutPath = "/var/log/omlx.log";
      StandardErrorPath = "/var/log/omlx.log";
    };
  };
}
