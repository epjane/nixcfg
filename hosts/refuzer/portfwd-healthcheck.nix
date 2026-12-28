{
  config,
  pkgs,
  lib,
  ...
}:

let
  ntfyUrl = "https://ntfy.sh";
  ntfyEnvFile = "/etc/ntfy.env";

  healthCheck = pkgs.writeShellApplication {
    name = "portfwd-healthcheck";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.nmap
      pkgs.curl
    ];

    text = ''
      set -u

      # NTFY_URL / PORTFWD_NTFY_TOPIC arrive from EnvironmentFile=${ntfyEnvFile},
      # which systemd reads as root: the unprivileged service needs no read access.
      if [ -z "''${PORTFWD_NTFY_TOPIC:-}" ]; then
        echo "portfwd-healthcheck: PORTFWD_NTFY_TOPIC unset; is ${ntfyEnvFile} missing?" >&2
        exit 1
      fi
      ntfy_url="''${NTFY_URL:-${ntfyUrl}}"

      status_file="$STATE_DIRECTORY/status"

      if [[ -f "$status_file" ]]; then did_exist=true; else did_exist=false; fi

      nmap_output=$(nmap -Pn refuzer.confuzer.cloud -p 443 2>&1 || true)

      # A broken probe must not be reported as an outage: keep the stored state.
      if ! printf '%s\n' "$nmap_output" | grep -q '443/tcp'; then
        echo "portfwd-healthcheck: no 443/tcp line in nmap output; state unchanged" >&2
        printf '%s\n' "$nmap_output" >&2
        exit 1
      fi

      if printf '%s\n' "$nmap_output" | grep -q '443/tcp.*open'; then
        touch "$status_file"
      else
        rm -f "$status_file"
      fi


      # only alert on state changes
      title=""; priority=""
      if [[ "$did_exist" == true && ! -f "$status_file" ]]; then
        title="🔴 refuzer portfwd down"; priority=5
      elif [[ "$did_exist" != true && -f "$status_file" ]]; then
        title="🟢 refuzer portfwd up"; priority=4
      fi

      if [[ -n "$title" ]]; then
        echo "sending alert: $title"
        curl --silent --show-error --fail --location --max-time 30 --output /dev/null \
          -H "X-Priority: $priority" \
          -H "Title: $title" \
          --data-binary "$nmap_output" \
          "$ntfy_url/$PORTFWD_NTFY_TOPIC" \
          || echo "portfwd-healthcheck: publishing to ntfy failed" >&2
      fi
    '';
  };
in
{
  systemd.services.portfwd-healthcheck = {
    description = "Port forward health check (ntfy alert)";
    serviceConfig = {
      Type = "oneshot";
      User = "user";
      EnvironmentFile = ntfyEnvFile;
      # was /tmp/.portfwd-status (tmpfs-cleanable, world-writable dir)
      StateDirectory = "portfwd-healthcheck";
      TimeoutStartSec = 2 * 60;
      ExecStart = "${healthCheck}/bin/portfwd-healthcheck";
      StandardOutput = "journal";
      StandardError = "journal";
    };
  };

  systemd.timers.portfwd-healthcheck = {
    description = "Port forward health check every 5 min";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*:0/5";
      RandomizedDelaySec = 30;
      Persistent = true;
    };
  };

  environment.systemPackages = [
    healthCheck
    pkgs.nmap
    pkgs.curl
  ];
}
