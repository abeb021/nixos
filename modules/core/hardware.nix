{ ... }:
{
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;

  services.tlp = {
    enable = true;
    settings = {
      START_CHARGE_THRESH_BAT0 = 60;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };
  services.udev.extraRules = ''
    # Prevent libinput from treating Huawei WMI hotkeys as a second keyboard
    ACTION=="add|change", KERNEL=="event*", ATTRS{name}=="Huawei WMI hotkeys", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';
}
