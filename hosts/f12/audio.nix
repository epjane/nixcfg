{
  config,
  pkgs,
  lib,
  ...
}:

let
  reaper-pw-jack = pkgs.reaper.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      desktop="$out/share/applications/cockos-reaper.desktop"
      substituteInPlace "$desktop" --replace-fail 'Exec=reaper' 'Exec=pw-jack reaper'
      substituteInPlace "$desktop" --replace-fail 'Name=REAPER' 'Name=REAPER (pw-jack)'
    '';
  });
in
{
  home.packages = with pkgs; [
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

  home.file.".lv2".source = "${config.home.path}/lib/lv2";
  home.file.".vst".source = "${config.home.path}/lib/vst";
  home.file.".vst3".source = "${config.home.path}/lib/vst3";

  systemd.user.services.set-mic-volume = {
    Unit = {
      Description = "Set microphone volume";
      After = [
        "pipewire.service"
        "wireplumber.service"
      ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.pamixer}/bin/pamixer --default-source --set-volume 30";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
