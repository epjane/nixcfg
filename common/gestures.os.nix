{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.my.gestures;
in
{
  options.my.gestures = {
    users = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [ "user" ];
      description = ''
        Accounts granted access to {literal}`/dev/input` and to
        {command}`ydotoold` (i.e. that join the `input` and
        {option}`programs.ydotool.group` groups).
      '';
    };
  };

  config = lib.mkIf (cfg.users != [ ]) {
    environment.systemPackages = with pkgs; [
      ydotool
      libinput-gestures
    ];

    programs.ydotool.enable = true;
    services.libinput.enable = true;

    environment.sessionVariables = {
      YDOTOOL_SOCKET = "/run/ydotoold/socket";
    };

    systemd.user.services.libinput-gestures = {
      description = "Libinput Gestures";
      wantedBy = [ "default.target" ];

      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.libinput-gestures}/bin/libinput-gestures";
        Restart = "on-failure";
      };
    };

    users.groups.input = { };

    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [
        "input"
        config.programs.ydotool.group
      ];
    });
  };
}
