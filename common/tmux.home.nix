{
  config,
  pkgs,
  repoDir,
  ...
}:

{
  home.packages = with pkgs; [
    tmux
  ];

  home.file.".tmux.conf".source = config.lib.file.mkOutOfStoreSymlink "${repoDir}/appcfg/tmux.conf";
}
