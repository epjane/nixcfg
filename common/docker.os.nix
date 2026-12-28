{
  config,
  lib,
  ...
}:
let
  cfg = config.my.docker;
in
{
  options.my.docker = {
    enable = lib.mkEnableOption "the Docker daemon";

    users = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [ "user" ];
      description = ''
        Accounts added to the {env}`docker` group, i.e. allowed to talk to the
        daemon without {command}`sudo`. This is equivalent to granting
        {env}`root` on the host.
      '';
    };
  };

  config = {
    # only ever set `true` here so a host can still say
    # `virtualisation.docker.enable = false` without merging a boolean clash
    virtualisation.docker.enable = lib.mkIf (cfg.enable || cfg.users != [ ]) true;

    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [ "docker" ];
    });
  };
}
