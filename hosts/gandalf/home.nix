{
  pkgs,
  config,
  username,
  ...
}:
{
  programs.home-manager.enable = true;
  home.stateVersion = "27.05";

  home.username = username;
  home.homeDirectory = "/Users/${username}";

  home.packages = with pkgs; [
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    initContent = pkgs.lib.mkBefore ''
      # treat "#" as a comment only when it begins a word
      setopt interactive_comments

      # dedupe: path_helper + Homebrew leave duplicates behind
      typeset -U path fpath

      eval "$(/opt/homebrew/bin/brew shellenv zsh)"
      path=("${config.home.homeDirectory}/.local/bin" $path)
    '';
  };

  # zsh gets path from initContent above, but for non-zsh login shells we need this:
  home.sessionPath = [
    "/run/current-system/sw/bin"
    "${config.home.homeDirectory}/.local/bin"
  ];
}
