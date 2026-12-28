{
  config,
  pkgs,
  lib,
  ...
}:

{
  home.packages = with pkgs; [
    pinentry-gnome3
  ];

  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-gnome3;
    defaultCacheTtl = 3600;
    maxCacheTtl = 7200;
  };
}
