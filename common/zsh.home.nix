{
  config,
  pkgs,
  repoDir,
  ...
}:

{
  home.packages = with pkgs; [
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-z
  ];

  programs.zsh.enable = false; # don't autogenerate ~/.zshrc
  home.file.".zshrc".source = config.lib.file.mkOutOfStoreSymlink "${repoDir}/appcfg/zshrc";
}
