{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.vscodium = {
    enable = true;
    package = pkgs.vscodium;

    profiles.default.extensions = with pkgs.nix-vscode-extensions.open-vsx; [
      jnoortheen.nix-ide # nix
      mads-hartmann.bash-ide-vscode # bash
      timonwong.shellcheck # bash
      ms-python.python # python
      detachhead.basedpyright # python
      golang.go # golang
      esbenp.prettier-vscode # html/css/js/ts
      dbaeumer.vscode-eslint # html/css/js/ts
      vue.volar # vuejs
      ms-azuretools.vscode-docker # docker
    ];
  };
}
