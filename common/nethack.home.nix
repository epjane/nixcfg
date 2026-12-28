{
  config,
  pkgs,
  repoDir,
  ...
}:

{
  home.packages = with pkgs; [
    nethack
  ];

  home.file.".nethackrc".source = config.lib.file.mkOutOfStoreSymlink "${repoDir}/appcfg/nethackrc";
}
