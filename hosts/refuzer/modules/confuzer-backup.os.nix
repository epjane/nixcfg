{
  pkgs,
  username,
  ...
}:

let
  backupScriptPkg = pkgs.writeShellScriptBin "confuzer-backup" ''
    export TZ=UTC

    log="/var/log/confuzer-backup/backup.log"
    snapshot_file="/var/lib/confuzer-backup/snapshot.txt"
    remote="jane@confuzer.cloud"
    port=2230
    identity="/home/${username}/.ssh/confuzer"
    local_pool="stack"

    remote_datasets="
    brick/media
    brick/nextcloud
    brick/osbackup
    brick/websites

    slick/minecraft
    slick/database
    "
    remote_datasets="$(echo "$remote_datasets" | grep -v '^$')"

    ssh_cmd() {
      ${pkgs.openssh}/bin/ssh -i "$identity" \
        -o MACs=hmac-md5 \
        -o StrictHostKeyChecking=accept-new \
        -p "$port" "$remote" "$@"
    }

    if [[ "$1" != "-n" ]]; then
      echo "----------------------------------------------------" | tee -a "$log"
      echo "Starting new round of shots. Snapshots! date: $(date)" | tee -a "$log"
      new_snapshot=$(ssh_cmd "date +%Y-%m-%d_%H:%M:%S")_backup

      for pool_dataset in $remote_datasets; do
        echo "snapshotting $pool_dataset"
        ssh_cmd "zfs snapshot ''${pool_dataset}@''${new_snapshot}"
      done

      echo "$new_snapshot" | tee "$snapshot_file"
    fi

    echo "----------------------------------------------------" | tee -a "$log"
    echo "Starting new round of backups. Backups! date: $(date)" | tee -a "$log"
    new_snapshot=$(cat "$snapshot_file")

    for pool_dataset in $remote_datasets; do
      dataset=$(echo "$pool_dataset" | cut -f2 -d/)
      until ${pkgs.zfs}/bin/zfs list -t snapshot | grep "$dataset@$new_snapshot"; do
        old_snapshot=$(${pkgs.zfs}/bin/zfs list -t snapshot -o name,creation -s creation -r "''${local_pool}/''${dataset}" | tail -1 | cut -d ' ' -f 1 | cut -d '@' -f 2)
        echo "receiving ''${pool_dataset} from ''${remote}, old: ''${old_snapshot}" | tee -a "$log"

        if [[ -z "$old_snapshot" ]]; then
          echo "receiving for the first time, not incremental" | tee -a "$log"
          ${pkgs.openssh}/bin/ssh -i "$identity" \
            -o MACs=hmac-md5 -o StrictHostKeyChecking=accept-new -p "$port" "$remote" \
            "zfs send -R ''${pool_dataset}@''${new_snapshot}" | \
            ${pkgs.pv}/bin/pv | ${pkgs.zfs}/bin/zfs recv -Fdu "$local_pool"
        else
          echo "receiving incremental" | tee -a "$log"
          ${pkgs.openssh}/bin/ssh -i "$identity" \
            -o MACs=hmac-md5 -o StrictHostKeyChecking=accept-new -p "$port" "$remote" \
            "zfs send -R -I ''${pool_dataset}@''${old_snapshot} ''${pool_dataset}@''${new_snapshot}" | \
            ${pkgs.pv}/bin/pv | ${pkgs.zfs}/bin/zfs recv -Fdu "$local_pool"
        fi
        date | tee -a "$log"
      done
    done

    echo "Done! date: $(date)" | tee -a "$log"
  '';

in
{
  systemd.tmpfiles.rules = [
    "d /var/log/confuzer-backup 0755 ${username} users -"
    "d /var/lib/confuzer-backup 0755 ${username} users -"
  ];

  systemd.services.confuzer-backup = {
    description = "Confuzer ZFS Backup";
    serviceConfig = {
      Type = "oneshot";
      User = username;
      ExecStart = "${backupScriptPkg}/bin/confuzer-backup";
      StateDirectory = "confuzer-backup";
      LogsDirectory = "confuzer-backup";
      StandardOutput = "journal";
      StandardError = "journal";
    };
  };

  systemd.timers.confuzer-backup = {
    description = "Daily backup timer";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "04:00";
      Persistent = true;
    };
  };

  environment.systemPackages = with pkgs; [
    backupScriptPkg
    zfs
    pv
    nmap
    curl
    openssh
  ];
}
