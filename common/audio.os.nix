{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    pipewire.jack # run jack apps with pw-jack
  ];

  nixpkgs.config.allowUnfreePackages = [ "reaper" ];

  # https://nixos.wiki/wiki/PipeWire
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
}
