{
  config,
  pkgs,
  lib,
  ...
}:

let
  freerdp-fixed = pkgs.freerdp.overrideAttrs (old: {
    version = "3.33.1";

    src = pkgs.fetchFromGitHub {
      owner = "FreeRDP";
      repo = "FreeRDP";
      rev = "3.33.1";
      hash = "sha256-MjfkJKZhVq2Kp4JvUy04CtwXZFslO6RMmOgBTIf4duk=";
    };
  });
  reaper-pw-jack = pkgs.reaper.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      desktop="$out/share/applications/cockos-reaper.desktop"
      substituteInPlace "$desktop" --replace-fail 'Exec=reaper' 'Exec=pw-jack reaper'
      substituteInPlace "$desktop" --replace-fail 'Name=REAPER' 'Name=REAPER (pw-jack)'
    '';
  });
in
{
  programs.home-manager.enable = true;
  home.username = "user";
  home.homeDirectory = "/home/user";
  home.packages = with pkgs; [
    # GNOME
    pinentry-gnome3
    gnomeExtensions.appindicator
    gnomeExtensions.middle-click-to-close-in-overview
    gnomeExtensions.swap-finger-gestures-3-to-4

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
    freerdp-fixed

    # Coding
    kdePackages.konsole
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

    # Music
    reaper-pw-jack # reaper # unfree
    qpwgraph
    audacity
    tenacity
    pulseaudio # provides parecord and pactl
    reco # gui to record mic/system

    # LV2 Plugins
    mda_lv2
    distrho-ports
    swh_lv2
    lsp-plugins
    calf
    gxplugins-lv2
    x42-plugins
    zam-plugins
    dragonfly-reverb
    chow-tape-model

    # Synths
    surge-xt
    yoshimi
    zynaddsubfx
    fluidsynth
    sfizz
    samplv1
    synthv1
    padthv1

    # Drums
    hydrogen
    drumgizmo
    drumkv1
    x42-avldrums
    geonkick
  ];

  xdg.enable = true;
  xdg.mimeApps = {
    enable = true;

    defaultApplicationPackages = with pkgs; [
      firefox
      gnome-text-editor
      loupe
      papers
      vlc
      file-roller
      nautilus
    ];

    defaultApplications = {
      # Browser
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";

      # Text
      "text/plain" = "org.gnome.TextEditor.desktop";
      "text/markdown" = "org.gnome.TextEditor.desktop";
      "text/richtext" = "org.gnome.TextEditor.desktop";
      "text/csv" = "org.gnome.TextEditor.desktop";
      "text/tab-separated-values" = "org.gnome.TextEditor.desktop";

      # Source code and configuration
      "application/json" = "org.gnome.TextEditor.desktop";
      "application/xml" = "org.gnome.TextEditor.desktop";
      "text/xml" = "org.gnome.TextEditor.desktop";
      "text/css" = "org.gnome.TextEditor.desktop";
      "text/javascript" = "org.gnome.TextEditor.desktop";
      "application/javascript" = "org.gnome.TextEditor.desktop";
      "text/x-shellscript" = "org.gnome.TextEditor.desktop";
      "application/x-shellscript" = "org.gnome.TextEditor.desktop";
      "text/x-python" = "org.gnome.TextEditor.desktop";
      "text/x-c" = "org.gnome.TextEditor.desktop";
      "text/x-c++" = "org.gnome.TextEditor.desktop";
      "text/x-rust" = "org.gnome.TextEditor.desktop";
      "text/x-go" = "org.gnome.TextEditor.desktop";
      "text/x-yaml" = "org.gnome.TextEditor.desktop";
      "text/x-toml" = "org.gnome.TextEditor.desktop";
      "text/x-ini" = "org.gnome.TextEditor.desktop";
      "text/x-makefile" = "org.gnome.TextEditor.desktop";

      # Documents - GNOME Papers
      "application/pdf" = "org.gnome.Papers.desktop";
      "application/epub+zip" = "org.gnome.Papers.desktop";
      "application/x-fictionbook+xml" = "org.gnome.Papers.desktop";
      "application/postscript" = "org.gnome.Papers.desktop";
      "image/vnd.djvu" = "org.gnome.Papers.desktop";

      # Images - GNOME Loupe
      "image/png" = "org.gnome.Loupe.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/gif" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
      "image/bmp" = "org.gnome.Loupe.desktop";
      "image/tiff" = "org.gnome.Loupe.desktop";
      "image/avif" = "org.gnome.Loupe.desktop";
      "image/heic" = "org.gnome.Loupe.desktop";
      "image/svg+xml" = "org.gnome.Loupe.desktop";
      "image/x-icon" = "org.gnome.Loupe.desktop";

      # Audio/Video - VLC
      "audio/*" = "vlc.desktop";
      "video/*" = "vlc.desktop";

      # Archives - GNOME File Roller
      "application/zip" = "org.gnome.FileRoller.desktop";
      "application/x-tar" = "org.gnome.FileRoller.desktop";
      "application/gzip" = "org.gnome.FileRoller.desktop";
      "application/x-gzip" = "org.gnome.FileRoller.desktop";
      "application/x-bzip2" = "org.gnome.FileRoller.desktop";
      "application/x-xz" = "org.gnome.FileRoller.desktop";
      "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
      "application/vnd.rar" = "org.gnome.FileRoller.desktop";
      "application/x-rar" = "org.gnome.FileRoller.desktop";
      "application/zstd" = "org.gnome.FileRoller.desktop";

      # Directories
      "inode/directory" = "org.gnome.Nautilus.desktop";
    };
  };

  #  services.kbfs.enable = true;
  programs.zsh.enable = false; # don't autogenerate ~/.zshrc

  home.file.".zshrc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/zshrc";
  home.file.".nethackrc".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/nethackrc";
  home.file.".tmux.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/git/epjane/nixcfg/appcfg/tmux.conf";
  home.file.".config/libinput-gestures.conf".source = ../../appcfg/libinput-gestures.conf;

  home.file.".lv2".source = "${config.home.path}/lib/lv2";
  home.file.".vst".source = "${config.home.path}/lib/vst";
  home.file.".vst3".source = "${config.home.path}/lib/vst3";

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

  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-gnome3;
    defaultCacheTtl = 3600;
    maxCacheTtl = 7200;
  };

  programs.git = {
    enable = true;
    package = pkgs.gitFull;

    signing = {
      format = "openpgp";
      key = "jane@vandymail.com";
      signByDefault = true;
    };

    settings = {
      user.name = "Jane Vandegriff";
      user.email = "jane@vandymail.com";

      gpg.format = "openpgp";

      alias.pushall = "!git remote | xargs -L1 git push --all";

      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "*" = {
        serverAliveInterval = 60;
        serverAliveCountMax = 3;
        compression = true;
      };

      confuzer = {
        user = "jane";
        hostname = "drive.confuzer.cloud";
        port = 2230;
        identityFile = "~/.ssh/confuzer";
      };

      refuzer = {
        user = "user";
        hostname = "refuzer.confuzer.cloud";
        port = 2231;
        identityFile = "~/.ssh/confuzer";
      };
    };
  };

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

  systemd.user.services.set-mic-volume = {
    Unit = {
      Description = "Set microphone volume";
      After = [ "pipewire.service" "wireplumber.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.pamixer}/bin/pamixer --default-source --set-volume 30";
    };
    Install.WantedBy = [ "default.target" ];
  };

  dconf.enable = true;
  dconf.settings = {
    # no error but doesn't work, used keyd in configuration.nix instead:
    # "org/gnome/desktop/input-sources/xkb-options" = {
    #   value = [ "caps:ctrl_modifier" ];
    # };

    "org/gnome/desktop/sound" = {
      allow-volume-above-100-percent = true;
    };

    # Disable Mouse Acceleration and set pointer speed to 3/4 the default value
    "org/gnome/desktop/peripherals/mouse" = {
      accel-profile = "flat"; # Disable mouse acceleration
      speed = 0.5; # Set mouse pointer speed to 3/4
    };

    # Touchpad pointer speed adjustment (same as mouse)
    "org/gnome/desktop/peripherals/touchpad" = {
      speed = 0.5; # Set touchpad pointer speed to 3/4
    };

    # Set GNOME Shell to Dark Mode (for both the shell and GTK apps)
    "org/gnome/desktop/interface" = {
      gtk-theme = "Adwaita-dark"; # Set GTK apps to use the dark theme
      icon-theme = "Adwaita"; # Optional: ensure icons match the dark theme
      color-scheme = "prefer-dark"; # Set the GNOME Shell to dark mode
      clock-format = "12h"; # Use AM/PM instead of 24h time
    };

    # Set GNOME to Dark Mode
    "org/gnome/shell" = {
      gtk-theme = "Adwaita-dark"; # Change to Dark Mode theme
      always-show-log-out = true; # Bring back the logout button when there's 1 user
      disable-user-extensions = false;
      disabled-extensions = [ ];
      enabled-extensions = [
        pkgs.gnomeExtensions.appindicator.extensionUuid
        pkgs.gnomeExtensions.middle-click-to-close-in-overview.extensionUuid
        pkgs.gnomeExtensions.swap-finger-gestures-3-to-4.extensionUuid
      ];
    };

    # disable suspend when plugged in and dim when idle
    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      idle-dim = false;
    };

    # disable automatic screen blank
    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };

    # GNOME Media Keys (custom keybindings)
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/file-explorer/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gnome-disks/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/codium/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/libreoffice-writer/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/settings/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/suspend/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/keepassxc/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/calculator/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/firefox/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/firefox-private-window/"
      ];
    };

    # Terminal keybinding (Super + Return)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
      name = "Terminal";
      command = "konsole";
      binding = "<Super>Return";
    };

    # File Explorer keybinding (Super + E)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/file-explorer" = {
      name = "File Explorer";
      command = "nautilus --new-window";
      binding = "<Super>e";
    };

    # GNOME Disks keybinding (Super + D)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gnome-disks" = {
      name = "GNOME Disks";
      command = "gnome-disks";
      binding = "<Super>d";
    };

    # Codium keybinding (Super + I)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/codium" = {
      name = "Codium";
      command = "codium";
      binding = "<Super>i";
    };

    # LibreOffice Writer keybinding (Super + W)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/libreoffice-writer" = {
      name = "LibreOffice Writer";
      command = "libreoffice --writer";
      binding = "<Super>w";
    };

    # Settings keybinding (Super + S)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/settings" = {
      name = "Settings";
      command = "gnome-control-center";
      binding = "<Super>s";
    };

    # Suspend keybinding (Super + Alt + S)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/suspend" = {
      name = "Suspend";
      command = "systemctl suspend";
      binding = "<Super><Alt>s";
    };

    # KeePassXC keybinding (Super + K)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/keepassxc" = {
      name = "KeePassXC";
      command = "keepassxc";
      binding = "<Super>k";
    };

    # Calculator keybinding (Super + C)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/calculator" = {
      name = "Calculator";
      command = "gnome-calculator";
      binding = "<Super>c";
    };

    # Firefox keybinding (Super + B)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/firefox" = {
      name = "Firefox";
      command = "firefox";
      binding = "<Super>b";
    };

    # Firefox Private Window keybinding (Super + Alt + B)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/firefox-private-window" = {
      name = "Firefox Private Window";
      command = "firefox --private-window";
      binding = "<Super><Alt>b";
    };

    # VSCodium (Super + I)
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vscodium" = {
      name = "VSCodium";
      command = "codium";
      binding = "<Super>i";
    };

    "org/gnome/shell/keybindings" = {
      toggle-quick-settings = [ ]; # Unbind Super + S from the Quick Settings menu
    };

    # Workspace switching (Super+1 to Super+0)
    "org/gnome/desktop/wm/keybindings" = {
      toggle-fullscreen = [ "<Super>backslash" ];

      switch-to-workspace-1 = [ "<Super>1" ];
      switch-to-workspace-2 = [ "<Super>2" ];
      switch-to-workspace-3 = [ "<Super>3" ];
      switch-to-workspace-4 = [ "<Super>4" ];
      switch-to-workspace-5 = [ "<Super>5" ];
      switch-to-workspace-6 = [ "<Super>6" ];
      switch-to-workspace-7 = [ "<Super>7" ];
      switch-to-workspace-8 = [ "<Super>8" ];
      switch-to-workspace-9 = [ "<Super>9" ];
      switch-to-workspace-10 = [ "<Super>0" ];

      move-to-workspace-1 = [ "<Super><Alt>1" ];
      move-to-workspace-2 = [ "<Super><Alt>2" ];
      move-to-workspace-3 = [ "<Super><Alt>3" ];
      move-to-workspace-4 = [ "<Super><Alt>4" ];
      move-to-workspace-5 = [ "<Super><Alt>5" ];
      move-to-workspace-6 = [ "<Super><Alt>6" ];
      move-to-workspace-7 = [ "<Super><Alt>7" ];
      move-to-workspace-8 = [ "<Super><Alt>8" ];
      move-to-workspace-9 = [ "<Super><Alt>9" ];
      move-to-workspace-10 = [ "<Super><Alt>0" ];

      begin-resize = [ "<Super>comma" ]; # Super+, to resize windows
      begin-move   = [ "<Super>period" ]; # Super+. to move windows
    };

    # Unbind Super+number from GNOME Shell pinned app shortcuts
    "org/gnome/shell/keybindings" = {
      switch-to-application-1 = [ ];
      switch-to-application-2 = [ ];
      switch-to-application-3 = [ ];
      switch-to-application-4 = [ ];
      switch-to-application-5 = [ ];
      switch-to-application-6 = [ ];
      switch-to-application-7 = [ ];
      switch-to-application-8 = [ ];
      switch-to-application-9 = [ ];
      switch-to-application-10 = [ ];
    };

    # Close Window using Super+X or GNOME built-in keybinding (Alt+F4)
    "org/gnome/desktop/wm/keybindings" = {
      close = [
        "<Alt>F4"
        "<Super>x"
      ];
    };

    "org/gnome/desktop/wm/preferences" = {
      focus-mode = "sloppy";
      #auto-raise = true;
    };

    "org/gnome/desktop/wm/keybindings" = {
      "switch-applications" = [ "<Super>Tab" ]; # Unbind the "Alt+Tab" from switching applications and use "Super+Tab instead"
      "switch-windows" = [ "<Alt>Tab" ]; # Bind "Alt+Tab" to switch windows
    };
  };

}
