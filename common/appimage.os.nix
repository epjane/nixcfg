{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    appimage-run
  ];

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
}
