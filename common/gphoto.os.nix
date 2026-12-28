{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # https://discourse.nixos.org/t/mounting-of-camera-not-working-gphoto2-canon-camera/24038/6
    gphoto2
    gphoto2fs
  ];

  programs.gphoto2.enable = true;
}
