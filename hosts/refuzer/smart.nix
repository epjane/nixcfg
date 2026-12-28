{
  config,
  lib,
  pkgs,
  ...
}:

let
  ntfyUrl = "https://ntfy.sh";
  ntfyEnvFile = "/etc/ntfy.env";

  # smartd runs this on every warning/error, with SMARTD_* env vars set
  # and the message on stdin.
  smartdNtfy = pkgs.writeShellScript "smartd-ntfy" ''
    PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.gnused
        pkgs.curl
      ]
    }

    # Drain stdin so smartd never sees a SIGPIPE.
    cat >/dev/null 2>&1 || true

    # The topic comes from the machine-local file. Loaded here (not via the
    # unit's EnvironmentFile=) so the hook also works when run by hand, and so
    # it does not depend on smartd forwarding its environment to `-M exec`.
    # shellcheck disable=SC1090
    [ -r ${ntfyEnvFile} ] && . ${ntfyEnvFile}
    NTFY_URL="''${NTFY_URL:-${ntfyUrl}}"

    if [ -z "''${SMART_NTFY_TOPIC:-}" ]; then
      echo "smartd-ntfy: SMART_NTFY_TOPIC unset; check ${ntfyEnvFile}" >&2
      exit 0   # one stderr line for smartd's log; don't fail the notification hook
    fi

    failtype=''${SMARTD_FAILTYPE:-Warning}
    subject=''${SMARTD_SUBJECT:-"''${failtype} on ''${SMARTD_DEVICE:-unknown}"}
    msg=''${SMARTD_FULLMESSAGE:-''${SMARTD_MESSAGE:-}}

    case "$failtype" in
      Fail|Temp|SelfTest|Messages|Hardware|Repart|Usage)         tags="rotating_light,warning"; prio=high ;;
      PreFailure|PowerOn)                                        tags="bulb";                  prio=default ;;
      EmailTest)                                                 tags="white_check_mark";      prio=low ;;
      *)                                                         tags="information_source";    prio=default ;;
    esac

    # Same fields as confuzer, but with real line breaks kept.
    body=$(printf '%s\nDevice: %s\nTime: %s\n\n%s' \
      "$failtype" "''${SMARTD_DEVICE:-?}" "''${SMARTD_TFIRST:-?}" "$msg")

    # --data-binary = verbatim body (no url-encoding, newlines preserved)
    # --output /dev/null = swallow ntfy's JSON reply, so smartd's log stays clean
    #   and any real failure still surfaces as the one stderr line below.
    ${pkgs.curl}/bin/curl \
      --silent --show-error --fail --output /dev/null --max-time 30 \
      -H "Title: $subject" \
      -H "Tags: $tags" \
      -H "Priority: $prio" \
      -H "Content-Type: text/plain; charset=utf-8" \
      --data-binary "$body" \
      "$NTFY_URL/$SMART_NTFY_TOPIC" \
      || echo "smartd-ntfy: publishing to ntfy failed" >&2
  '';
in
{
  services.smartd = {
    enable = true;
    autodetect = true;

    # Bring our own `-M exec`: turn off every built-in channel so the nixpkgs
    # module does not inject its own `-m <nomailer> -M exec <smartd-notify.sh>`.
    # (With GNOME here, x11 + wall default to enabled -> they would clash.)
    notifications = {
      mail.enable = false;
      wall.enable = false;
      x11.enable = false;
      systembus-notify.enable = false;
    };

    # Appended after the module default ("-a"), so we keep full SMART
    # monitoring and add: offline data collection, short test daily at 15:00,
    # long test on the 1st of the month at 16:00, and ntfy delivery.
    # Add `-M test` for the first deploy to get a startup notification, then remove it.
    defaults.monitored = lib.mkAfter "-o on -s (S/../.././15|L/../01/./16) -m <nomailer> -M exec ${smartdNtfy}";
  };

  systemd.services.smartd.after = [ "network-online.target" ];
  systemd.services.smartd.wants = [ "network-online.target" ];

  environment.systemPackages = [
    pkgs.smartmontools
    pkgs.curl
  ];
}
