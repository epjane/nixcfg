# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-25fef4c3-6b56-4797-b310-302cbd9d86f2".device =
    "/dev/disk/by-uuid/25fef4c3-6b56-4797-b310-302cbd9d86f2";
  networking.hostName = "f12"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone
  time.timeZone = "America/New_York";

  # Select internationalisation properties
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    # options = "rctrl:ends,ralt:home";
  };
  # console.useXkbConfig = true;

  # services.xserver.xkbOptions = [
  # services.xserver.xkbExtraConfig = ''
  #     key <RALT> {        [ Home ] };    # Change Right Alt to Home
  #     key <RCTL> {        [ End ] };     # Change Right Ctrl to End
  #   '';

  #https://unix.stackexchange.com/questions/377600/in-nixos-how-to-remap-caps-lock-to-control/776816#776816
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ];
        settings = {
          main = {
            #when pressed with another key, acts as Ctrl (e.g. Ctrl-C, Ctrl-V)
            #when pressed and released without pressing another key, acts as Esc
            # capslock = "overload(control, esc)";

            #act as just Ctrl for compatibility with minecraft
            capslock = "rightcontrol";

            rightalt = "home";
            rightcontrol = "end";
            # "meta+semicolon" = "command(/toggle-top.sh)";
          };
        };
      };
    };
  };

  # https://community.frame.work/t/enable-trim-unmap-on-the-storage-expansion-card/8885
  services.udev.extraRules = ''
    ACTION=="add|change", ATTRS{idVendor}=="13fe", ATTRS{idProduct}=="6500", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"
  '';

  # Enable CUPS to print documents
  services.printing.enable = true;

  #https://nixos.wiki/wiki/PipeWire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # media-session.enable = true;
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        # to check current settings: pw-metadata -n settings
        # after rebuilding: systemctl restart --user pipewire.service
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 128; # was 1024
        "default.clock.min-quantum" = 128; # was 32
        "default.clock.max-quantum" = 128; # was 2048
      };
    };
  };

  # musnix
  musnix.enable = true;

  # the latency seems fine without the musnix kernel, so the following is not needed:
  # musnix.kernel.realtime = true; # enable PREEMPT_RT kernel, this fails to provide i915 module
  # hardware.intelgpu.loadInInitrd = false; # disable loading i915 early in initrd
  # boot.kernelParams = [
  #   "xe.force_probe=a7a9" # force using xe graphics driver
  #   "i915.force_probe=!a7a9" # disable i915
  # ];

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "konsole";
  };

  # User account
  users.users.user = {
    # username is "user"
    isNormalUser = true;
    description = "Jane V.";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "dialout"
      "docker"
      "input"
      "ydotool"
    ];
    # packages = with pkgs; [
    # ];
  };

  # Exceptions to unfree packages must be managed here since home-manager is configured to use system nixpkgs
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "SpaceCadetPinball"
      "unrar"
      "reaper"
    ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    pipewire.jack # run jack apps with pw-jack

    eddie # AirVPN

    appimage-run

    # https://discourse.nixos.org/t/mounting-of-camera-not-working-gphoto2-canon-camera/24038/6
    gphoto2
    gphoto2fs

    ydotool
    libinput-gestures
  ];

  programs.gphoto2.enable = true;
  programs.ydotool.enable = true;
  services.libinput.enable = true;

  environment.sessionVariables = {
    YDOTOOL_SOCKET = "/run/ydotoold/socket";
  };

  systemd.user.services.libinput-gestures = {
    description = "Libinput Gestures";
    wantedBy = [ "default.target" ];

    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.libinput-gestures}/bin/libinput-gestures";
      Restart = "on-failure";
    };
  };

  # Some programs need SUID wrappers, can be configured further or are started in user sessions
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon
  # services.openssh.enable = true;

  # Open ports in the firewall
  networking.firewall.allowedTCPPorts = [
    # 1623 # pico-walk game server
  ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether:
  # networking.firewall.enable = false;

  # virtualisation.virtualbox.host.enable = true;
  # users.extraGroups.vboxusers.members = [ "user-with-access-to-virtualbox" ];

  virtualisation.docker = {
    enable = true;
  };

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
}
