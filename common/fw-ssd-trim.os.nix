{ ... }:

{
  # https://community.frame.work/t/enable-trim-unmap-on-the-storage-expansion-card/8885
  services.udev.extraRules = ''
    ACTION=="add|change", ATTRS{idVendor}=="13fe", ATTRS{idProduct}=="6500", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"
  '';
}
