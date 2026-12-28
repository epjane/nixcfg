{
  config,
  lib,
  pkgs,
  ...
}:

let
  ntfyUrl = "https://ntfy.sh";
  ntfyEnvFile = "/etc/ntfy.env";

  # zed.rc is rendered as `KEY="value"` and sourced by the zedlets with a POSIX
  # shell, so this $( ) runs at notification time (as root) rather than at eval
  # time: the topic never reaches git, the nix store, or /etc/zfs/zed.d/zed.rc.
  readTopic =
    key:
    builtins.concatStringsSep "; " [
      "t=$(${pkgs.gnused}/bin/sed -n 's|^${key}=||p' ${ntfyEnvFile})"
      ''[ -n "$t" ] || echo "zed: ${key} missing from ${ntfyEnvFile}" >&2''
      ''printf '%s' "$t"''
    ];
in
{
  services.zfs.zed.settings = {
    ZED_NTFY_TOPIC = "$(${readTopic "ZFS_NTFY_TOPIC"})";
    ZED_NTFY_URL = ntfyUrl;

    ZED_NOTIFY_VERBOSE = true;
    ZED_NOTIFY_INTERVAL_SECS = 3600;
    ZED_SCRUB_AFTER_RESILVER = true;
    ZED_USE_ENCLOSURE_LEDS = false;
  };

  # zed.d handlers are plain shell scripts, and zed_notify_ntfy() itself calls
  # zed_check_cmd curl sed -> without these on PATH every notification fails
  # ("cannot find \"curl\"").
  systemd.services.zfs-zed.path = [
    pkgs.curl
    pkgs.gnused
    pkgs.util-linux
    pkgs.gawk
    config.boot.zfs.package
  ];

  systemd.services.zfs-zed.after = [ "network-online.target" ];
  systemd.services.zfs-zed.wants = [ "network-online.target" ];
  systemd.services.zfs-zed.restartTriggers = lib.optionals (
    config.environment.etc ? "zfs/zed.d/zed.rc"
  ) [ config.environment.etc."zfs/zed.d/zed.rc".source ];

  services.zfs.autoScrub.enable = true;
}
