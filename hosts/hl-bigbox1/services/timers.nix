{ pkgs, ... }:
{
  skyg.server.timers.jellyfin-backups = {
    OnCalendar = "daily";
    script = ''
      set -eu
      ${pkgs.rsync}/bin/rsync -avpzP --delete /opt/jellyfin /homelab/terra1/Data/apps/
    '';
  };

  systemd.services.jellyfin-backups = {
    after = [ "dns-boot-check.service" "homelab-terra1-Data-apps.mount" ];
    requires = [ "dns-boot-check.service" "homelab-terra1-Data-apps.mount" ];
  };
}
