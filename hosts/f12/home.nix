{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.home-manager.enable = true;
  home.username = "user";
  home.homeDirectory = "/home/user";

  imports = [
    ./default-apps.nix # mime types
    ./konsole.nix # replace gnome console with KDE konsole
    ./gpg.nix # gpg config (used for signing git commits)
    ./git.nix # git config, identity, and aliases
    ./ssh.nix # ssh hosts and config
    ./freerdp.nix # freerdp with a local patch to get it to work
    ./vscodium.nix # IDE and plugins
    ./audio.nix # VST/LV2 plugins, mic volume, etc.
    ./gnome.nix # gnome extensions, keyboard shortcuts, and UI settings
  ];

  home.packages = with pkgs; [
    # Zsh
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-z

    # Utils
    file
    wl-clipboard
    xdg-utils
    unzip
    htop
    glances
    tmux
    jq
    meld
    trashy
    file-roller

    # Coding
    python3
    go
    thonny
    godot
    arduino-ide
    nixfmt

    # Documents
    libreoffice
    nextcloud-client
    saber
    calibre

    # Web
    firefox
    ungoogled-chromium
    arp-scan
    nmap

    # Security
    keepassxc
    signal-desktop

    # Linux ISOs
    qbittorrent

    # Games
    aisleriot
    nethack
    space-cadet-pinball # unfree, requires unrar (also unfree)
    steam-run-free
    prismlauncher # minecraft

    # Photo/Drawing
    krita
    kdePackages.kolourpaint
    xournalpp
    inkscape
    filmulator

    # Video
    vlc
    kdePackages.kdenlive
    obs-studio
  ];

  programs.zsh.enable = false; # don't autogenerate ~/.zshrc

  home.file.".zshrc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/zshrc";
  home.file.".nethackrc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/nethackrc";
  home.file.".tmux.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/tmux.conf";
  home.file.".config/libinput-gestures.conf".source = ../../appcfg/libinput-gestures.conf;
}
