{
  config,
  pkgs,
  lib,
  ...
}:

let
  freerdp-fixed = pkgs.freerdp.overrideAttrs (old: {
    version = "3.33.1";

    src = pkgs.fetchFromGitHub {
      owner = "FreeRDP";
      repo = "FreeRDP";
      rev = "3.33.1";
      hash = "sha256-MjfkJKZhVq2Kp4JvUy04CtwXZFslO6RMmOgBTIf4duk=";
    };
  });
in
{
  home.packages = with pkgs; [
    freerdp-fixed
  ];
}
