{
  config,
  pkgs,
  lib,
  ...
}:

{
  home.packages = with pkgs; [
    kdePackages.konsole
  ];

  xdg.configFile."konsolerc".text = ''
    [Desktop Entry]
    DefaultProfile=Unlimited.profile

    MenuBar=Disabled

    [General]
    ConfigVersion=1

    [UiSettings]
    ColorScheme=
  '';

  xdg.dataFile."konsole/Unlimited.profile".text = ''
    [General]
    Name=Unlimited

    [Scrolling]
    HistoryMode=2
  '';

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "org.kde.konsole.desktop" ];
  };
}
