{ ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.journald.settings.Journal.SystemMaxUse = "1G";
}
