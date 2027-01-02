# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  pkgs,
  inputs,
  username,
  ...
}:

{
  imports = [
    inputs.nixos-hardware.nixosModules.framework-12-13th-gen-intel
    inputs.musnix.nixosModules.musnix

    ../../common
    ../../common/command-not-found.os.nix
    ../../common/locale.os.nix # language and localization
    ../../common/docker.os.nix # docker config and group
    ../../common/fw-ssd-trim.os.nix
    ../../common/konsole.os.nix # "open in konsole" right click context menu item in nautilus
    ../../common/zsh.os.nix # zsh as default shell
    ../../common/gestures.os.nix # libinput-gestures and ydotool
    ../../common/gphoto.os.nix # get images from digital camera
    ../../common/audio.os.nix # pipewire and musnix
    ../../common/appimage.os.nix # appimage-run
    ../../common/steam.os.nix # high octane gaming

    ./modules/keyboard-mapping.os.nix # remap keyboard keys
  ];

  nixpkgs.overlays = [
    inputs.nix-vscode-extensions.overlays.default
    inputs.filmulator.overlays.default

    # Eddie UI needs mono vendored inside its own lib dir, otherwise the
    # wrapper points at a mono that isn't in its RPATH.
    (final: prev: {
      eddie = prev.eddie.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          cp -L ${final.mono}/bin/mono $out/lib/eddie-ui/mono
          chmod +x $out/lib/eddie-ui/mono

          substituteInPlace $out/bin/eddie-ui --replace-fail \
            '${final.mono}/bin/mono' "$out/lib/eddie-ui/mono"
        '';
      });
    })

    (_final: prev: {
      nixfmt-tree = prev.nixfmt-tree.override { settings.formatter.nixfmt.options = [ "--strict" ]; };
    })
  ];

  my.gestures.users = [ username ];
  my.docker.users = [ username ];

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

  # Enable the X11 windowing system
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Enable CUPS to print documents
  services.printing.enable = true;

  # User account
  users.users.${username} = {
    isNormalUser = true;
    description = "Jane V.";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "dialout"
    ];
    # packages = with pkgs; [
    # ];
  };

  # Exceptions to unfree packages must be managed here since home-manager is configured to use system nixpkgs
  nixpkgs.config.allowUnfreePackages = [
    "SpaceCadetPinball"
    "unrar"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    eddie # AirVPN
  ];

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
}
