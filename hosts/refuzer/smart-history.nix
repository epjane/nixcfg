{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.smart-history;

  pyScript = pkgs.writeText "smart-history.py" ''
    """Track SMART attributes over time.

    Run as root:

        smart-history collect     snapshot every disk into the history CSV
        smart-history --disks     latest snapshot per disk
        smart-history --watch     latest defect/info attributes, one row per disk
        smart-history 198         history of one attribute id or name
        smart-history --changed   recorded changes (add --all for everything)
        smart-history --attrs     attribute ids and names seen so far
    """

    import argparse
    import csv
    import glob
    import json
    import os
    import subprocess
    import sys
    from datetime import datetime, timezone

    SMARTCTL = "${pkgs.smartmontools}/bin/smartctl"
    DATA_DIR = os.environ.get("SMART_HISTORY_DIR", "/var/lib/smart-history")
    CSV_PATH = os.path.join(DATA_DIR, "history.csv")
    LAST_DIR = os.path.join(DATA_DIR, "last")
    COL_W = 10

    CSV_FIELDS = [
        "time", "device", "serial", "model", "id", "name",
        "value", "worst", "thresh", "raw", "when_failed",
    ]

    DEVICE_GLOBS = ["/dev/sd[a-z]", "/dev/vd[a-z]", "/dev/nvme[0-9]n[0-9]"]

    # Attributes whose movement means trouble.
    WATCH_ATTRS = [${lib.concatStringsSep ", " (map toString cfg.watchAttributes)}]

    # Cumulative or informational: shown by --watch, ignored by --changed.
    INFO_ATTRS = [${lib.concatStringsSep ", " (map toString cfg.statusAttributes)}]

    WATCH_NVME = [
        "critical_warning", "media_errors", "available_spare", "percentage_used",
    ]


    # ---------------------------------------------------------------- querying

    def read_smartctl(device, dtype):
        """Return (json_or_None, error_text). smartctl uses bitmask exit codes."""
        try:
            proc = subprocess.run(
                [SMARTCTL, "-j", "-a", "-d", dtype, device],
                capture_output=True, text=True,
            )
        except OSError as exc:
            return None, str(exc)
        try:
            return json.loads(proc.stdout), (proc.stderr or "").strip()
        except json.JSONDecodeError:
            detail = (proc.stderr or proc.stdout or "no JSON").strip()
            return None, detail


    def has_real_data(data):
        """Guard against SCSI-only answers: INQUIRY data, no attribute table."""
        if not isinstance(data, dict):
            return False
        table = data.get("ata_smart_attributes", {}).get("table")
        return bool(table or data.get("nvme_smart_health_information_log"))


    def probe(device):
        """Try device types in order; return (json, dtype) or (None, reason)."""
        types = ["nvme", "auto"] if "/nvme" in device else ["sat", "auto"]
        reason = ""
        for dtype in types:
            data, reason = read_smartctl(device, dtype)
            if has_real_data(data):
                return data, dtype
        return None, reason or "no ATA/NVMe SMART data returned"


    def list_devices():
        found = [dev for pattern in DEVICE_GLOBS for dev in glob.glob(pattern)]
        return sorted(found)


    # ----------------------------------------------------------------- records

    def clean(value):
        """Make a field safe for a comma-separated CSV."""
        text = str(value if value is not None else "").replace(",", " ")
        text = text.replace('"', "").strip()
        return text or "unknown"


    def disk_summary(data):
        """Fields worth printing right after a snapshot."""
        passed = data.get("smart_status", {}).get("passed")
        health = "unknown" if passed is None else ("ok" if passed else "FAIL")
        table = data.get("ata_smart_attributes", {}).get("table") or []
        nvme = data.get("nvme_smart_health_information_log") or {}

        hours = (data.get("power_on_time") or {}).get("hours")
        if hours is None:
            hours = nvme.get("power_on_hours")
        if hours is None:
            hours = next(
                (a["raw"]["value"] for a in table if a.get("id") == 9), "n/a")

        watched = [
            f"{a['id']}:{a.get('raw', {}).get('value')}"
            for a in table if a.get("id") in WATCH_ATTRS
        ]
        watched += [f"{k}:{v}" for k, v in nvme.items() if k in WATCH_NVME]

        return {
            "serial": clean(data.get("serial_number")
                            or data.get("serial_number_suggested")),
            "model": clean(data.get("model_name") or data.get("device_model")),
            "health": health,
            "hours": hours,
            "watched": " ".join(watched),
        }


    def csv_rows(data, device, info, stamp):
        """One row per SMART attribute (ATA or NVMe), plus a health row."""
        rows = []
        for attr in data.get("ata_smart_attributes", {}).get("table") or []:
            rows.append([
                stamp, device, info["serial"], info["model"],
                str(attr.get("id", "")), clean(attr.get("name")),
                str(attr.get("value", "")), str(attr.get("worst", "")),
                str(attr.get("thresh", "")),
                str((attr.get("raw") or {}).get("value", "")),
                clean(attr.get("when_failed") or "-"),
            ])
        for key, value in (data.get("nvme_smart_health_information_log") or {}).items():
            rows.append([
                stamp, device, info["serial"], info["model"],
                "nvme", clean(key), "-", "-", "-", str(value), "-",
            ])
        rows.append([
            stamp, device, info["serial"], info["model"],
            "-", "__health__", "-", "-", "-", info["health"], "-",
        ])
        return rows


    # ---------------------------------------------------------------- collect

    def require_writable():
        try:
            os.makedirs(LAST_DIR, exist_ok=True)
            with open(CSV_PATH, "a"):
                pass
        except OSError as exc:
            sys.exit(f"cannot write {CSV_PATH}: {exc} (this needs root)")


    def collect():
        require_writable()
        stamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        seen = 0

        with open(CSV_PATH, "a", newline="") as handle:
            writer = csv.writer(handle, quoting=csv.QUOTE_ALL)
            if handle.tell() == 0:
                writer.writerow(CSV_FIELDS)

            for device in list_devices():
                data, dtype = probe(device)
                if data is None:
                    print(f"WARNING: {device}: {dtype}", file=sys.stderr)
                    continue

                info = disk_summary(data)
                writer.writerows(csv_rows(data, device, info, stamp))
                seen += 1

                snapshot = os.path.join(
                    LAST_DIR, os.path.basename(device) + ".json")
                with open(snapshot, "w") as raw:
                    json.dump(data, raw, indent=1)

                print(f"{device} [{dtype}] poh={info['hours']} "
                      f"health={info['health']} {info['serial']} "
                      f"{info['watched']}")

        total = sum(1 for _ in open(CSV_PATH))
        print(f"history now {total} lines at {CSV_PATH}")
        return 0 if seen else 1


    # -------------------------------------------------------------------- view

    def load_history():
        if not os.access(CSV_PATH, os.R_OK):
            sys.exit(f"{CSV_PATH} missing or not readable (run as root)")
        with open(CSV_PATH, newline="") as handle:
            return [row for row in csv.DictReader(handle) if row.get("device")]


    def is_watched(row):
        """Defect attributes only, so --changed stays meaningful."""
        if row["name"] == "__health__":
            return False
        if row["id"] == "nvme":
            return row["name"] in WATCH_NVME
        return row["id"].isdigit() and int(row["id"]) in WATCH_ATTRS


    def is_displayed(row):
        """Defect attributes plus cumulative/informational ones."""
        if is_watched(row):
            return True
        return row["id"].isdigit() and int(row["id"]) in INFO_ATTRS


    def column_label(row):
        """Column header: the attribute id, or the field name for NVMe logs."""
        return row["id"] if row["id"].isdigit() else str(row["name"])


    def sort_key(label):
        return (0, int(label), "") if label.isdigit() else (1, 0, label)


    def show_disks(rows):
        latest = {row["device"]: row for row in rows if row["name"] == "__health__"}
        for device in sorted(latest):
            row = latest[device]
            print(f"{row['time']} {row['device']:<10} {row['serial']:<18} "
                  f"{row['model']:<26} health={row['raw']}")
        return 0


    def show_watch(rows, wanted=None):
        cells = {}
        for row in rows:
            if not is_displayed(row):
                continue
            label = column_label(row)
            if wanted and label != str(wanted) and row["name"] != wanted:
                continue
            cells[(row["device"], label)] = row["raw"]

        if not cells:
            print("no matching attributes; see: smart-history --attrs")
            return 0

        columns = sorted({label for _, label in cells}, key=sort_key)
        devices = sorted({dev for dev, _ in cells})
        dev_w = max([len(d) for d in devices] + [6]) + 1
        width = max(
            [len(label) for label in columns]
            + [len(value) for value in cells.values()] + [6])

        print(f"{'device':<{dev_w}}"
              f"{"".join(label.rjust(width) for label in columns)}")
        for device in devices:
            line = "".join(
                cells.get((device, label), "-").rjust(width) for label in columns)
            print(f"{device:<{dev_w}}{line}")
        print("# headers are SMART attribute ids; names: smart-history --attrs")
        return 0


    def show_changed(rows, include_all):
        previous = {}
        for row in rows:
            if not (include_all or is_watched(row)):
                continue
            key = (row["device"], row["name"])
            old = previous.get(key)
            if old is not None and old != row["raw"]:
                print(f"{row['time']} {row['device']:<10} "
                      f"{row['name']:<28} {old} -> {row['raw']}")
            previous[key] = row["raw"]
        return 0


    def show_attrs(rows):
        pairs = {(r["id"], r["name"]) for r in rows if r["id"].isdigit()}
        for attr_id, name in sorted(pairs, key=lambda pair: int(pair[0])):
            print(attr_id, name)
        return 0


    def show_attribute(rows, wanted):
        for row in rows:
            if row["id"] != wanted and row["name"] != wanted:
                continue
            print(f"{row['time']} {row['device']:<10} {row['serial']:<18} "
                  f"{row['id']:>4} {row['name']:<26} raw={row['raw']:<12} "
                  f"value={row['value']:<4} worst={row['worst']:<4} "
                  f"when_failed={row['when_failed']}")
        return 0


    def view(argv):
        parser = argparse.ArgumentParser(
            prog="smart-history",
            description="Show SMART attribute history.",
            epilog="example: sudo smart-history 198 ; sudo smart-history --watch",
        )
        parser.add_argument("attr", nargs="?",
                            help="attribute id (198) or name "
                                 "(Offline_Uncorrectable)")
        parser.add_argument("--disks", action="store_true",
                            help="latest snapshot per disk")
        parser.add_argument("--watch", action="store_true",
                            help="latest watched attributes, one row per disk")
        parser.add_argument("--changed", action="store_true",
                            help="changes to defect attributes")
        parser.add_argument("--all", action="store_true",
                            help="with --changed: include every attribute")
        parser.add_argument("--attrs", action="store_true",
                            help="list attribute ids and names seen")
        args = parser.parse_args(argv)

        rows = load_history()
        if args.attrs:
            return show_attrs(rows)
        if args.disks:
            return show_disks(rows)
        if args.watch:
            return show_watch(rows, args.attr)
        if args.changed:
            return show_changed(rows, args.all)
        if args.attr is None:
            parser.print_help()
            return 0
        return show_attribute(rows, args.attr)


    def main(argv):
        if argv and argv[0] == "collect":
            return collect()
        return view(argv)


    if __name__ == "__main__":
        sys.exit(main(sys.argv[1:]))
  '';

  tool = pkgs.writeShellScriptBin "smart-history" ''
    exec ${pkgs.python3.interpreter} ${pyScript} "$@"
  '';
in
{
  options.services.smart-history = {
    enable = lib.mkEnableOption "periodic SMART attribute snapshots for trend tracking";

    calendar = lib.mkOption {
      type = lib.types.str;
      default = "Mon *-*-* 08:00:00";
      description = "systemd calendar expression for when to snapshot attributes.";
    };

    watchAttributes = lib.mkOption {
      type = with lib.types; listOf int;
      default = [
        5
        168
        170
        187
        188
        196
        197
        198
        199
        218
      ];
      example = [
        5
        197
        198
      ];
      description = ''
        Attribute ids whose value changes are reported by --changed and echoed
        to the journal after each snapshot. Use the union across your disks: a
        disk that lacks an id simply shows "-" in --watch.
      '';
    };

    statusAttributes = lib.mkOption {
      type = with lib.types; listOf int;
      default = [
        12
        192
        193
        231
        241
      ];
      description = ''
        Cumulative or informational attributes shown by --watch but ignored by
        --changed, because they move on every snapshot by definition.
      '';
    };
  };

  config = lib.mkMerge [
    { services.smart-history.enable = lib.mkDefault true; }

    (lib.mkIf cfg.enable {
      systemd.services.smart-history = {
        description = "Snapshot SMART attributes for trend tracking";
        serviceConfig = {
          Type = "oneshot";
          StateDirectory = "smart-history";
          ExecStart = "${tool}/bin/smart-history collect";
          Nice = 10;
          IOSchedulingClass = "idle";
        };
      };

      systemd.timers.smart-history = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = cfg.calendar;
          RandomizedDelaySec = "3h";
          Persistent = true;
        };
      };

      environment.systemPackages = [ tool ];
    })
  ];
}
