# refuzer-access.nix
{
  config,
  pkgs,
  lib,
  ...
}:

let
  usersDir = "/var/lib/refuzer-users";

  addUserService = pkgs.writeShellScriptBin "refuzer-add-user" ''
    set -euo pipefail

    if [[ $# -ne 1 ]] || [[ -z "$1" ]]; then
      echo "usage: $0 <username>"
      exit 1
    fi

    USERNAME="$1"
    CONFIG_FILE="${usersDir}/''${USERNAME}.caddy"

    if [[ -e "$CONFIG_FILE" ]]; then
      echo "user already exists: $USERNAME"
      exit 1
    fi

    PASSWORD="$(${pkgs.openssl}/bin/openssl rand -hex 16)"
    HASH="$(${pkgs.caddy}/bin/caddy hash-password --plaintext "$PASSWORD")"

    cat > "$CONFIG_FILE" <<EOF
    handle_path /''${USERNAME}/* {
      basicauth {
        ''${USERNAME} ''${HASH}
      }
      root * /stack/nextcloud/data/''${USERNAME}/files/
      file_server browse
    }
    EOF

    systemctl reload caddy

    echo "url: https://refuzer.confuzer.cloud/"
    echo "username: ''${USERNAME}"
    echo "password: ''${PASSWORD}"
  '';

in
{
  systemd.tmpfiles.rules = [
    "d ${usersDir} 0750 caddy caddy -"
  ];

  users.groups.www-data = {
    gid = 33;
  };
  
  users.users.caddy.extraGroups = [ "www-data" ];
  systemd.services.caddy.serviceConfig.SupplementaryGroups = [ "www-data" ];

  services.caddy = {
    enable = true;

    globalConfig = ''
      email jane@vandymail.com
      servers {
        metrics
      }
      admin localhost:2019
    '';

    virtualHosts = {
      "refuzer.confuzer.cloud" = {
        extraConfig = ''
          log {
            output file /var/lib/caddy/refuzer.access.log
          }
          handle / {
            header Content-Type text/html
            respond `<script>function redirectToUsername(e){e.preventDefault();window.location.href='/'+document.getElementById('username').value+'/';}</script><form onsubmit="redirectToUsername(event)"><label>Username: <input type="text" id="username" autofocus></label> <button type="submit">Submit</button></form>` 200
          }
          import ${usersDir}/*.caddy
        '';
      };
    };

    extraConfig = ''
      http://*.*.*.*, http://localhost {
        header Content-Type text/html
        respond `<a href="https://refuzer.confuzer.cloud">refuzer.confuzer.cloud</a>` 200
      }
    '';
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  environment.systemPackages = [ addUserService ];
}
