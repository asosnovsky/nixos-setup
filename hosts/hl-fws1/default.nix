{ pkgs, ... }:
{
  imports = [
    ./services
    ./hardware-configuration
    ./hardware.nix
    ./systemd.nix
  ];

  skyg = {
    user.enable = true;
    nixos = {
      common.ssh-server.enable = true;
      common.diagnix.enable = true;
      common.dns.enable = true;
      common.hardware.pipewire.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    v4l-utils
    libcec
  ];

  programs.nh.clean = {
    dates = "daily";
    extraArgs = "--keep-since 2d --keep 5";
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="cec", MODE="0664", TAG+="uaccess"
  '';
}
