{
  pkgs,
  username,
  ...
}:

{
  programs.home-manager.enable = true;
  home.username = username;
  home.homeDirectory = "/home/${username}";

  imports = [
    ../../common/default-apps.home.nix # mime types
    ../../common/konsole.home.nix # replace gnome console with KDE konsole
    ../../common/zsh.home.nix # zsh config and plugins
    ../../common/gpg.home.nix # gpg config (used for signing git commits)
    ../../common/git.home.nix # git config, identity, and aliases
    ../../common/tmux.home.nix # tmux config
    ../../common/freerdp.home.nix # freerdp with a local patch to get it to work
    ../../common/vscodium.home.nix # IDE and plugins
    ../../common/nethack.home.nix # nethack game
    ../../common/audio.home.nix # VST/LV2 plugins, mic volume, etc.
    ../../common/gestures.home.nix # libinput-gestures config file
    ../../common/gnome.home.nix # gnome extensions, keyboard shortcuts, and UI settings

    ./modules/ssh-client.home.nix # ssh hosts and config
  ];

  home.packages = with pkgs; [
    # Utils
    file
    wl-clipboard
    xdg-utils
    unzip
    htop
    glances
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
}
