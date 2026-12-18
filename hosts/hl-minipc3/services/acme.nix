{ config, pkgs, skyg-secrets, ... }:
{
  age.secrets.cloudflare-dns.file = skyg-secrets.cloudflare-dns;

  skyg.server.acme = {
    enable = true;
    credentialsFile = config.age.secrets.cloudflare-dns.path;
    certs."home.sosnovsky.ca" = {
      extraDomains = [ "*.home.sosnovsky.ca" ];
      postRun = "${pkgs.docker}/bin/docker restart caddy-caddy-1";
      orderBefore = [ "container-services-caddy" ];
    };
    certs."gitea.skyg.ca" = {
      extraDomains = [ "looprails.skyg.ca" ];
      postRun = "${pkgs.docker}/bin/docker restart caddy-caddy-1";
      orderBefore = [ "container-services-caddy" ];
    };
    # looprails.io plus the domains that redirect to it.
    certs."looprails.io" = {
      extraDomains = [
        "www.looprails.io"
        "looprails.net"
        "www.looprails.net"
        "looprails.org"
        "www.looprails.org"
        "looprails.app"
        "www.looprails.app"
        "looprails.ca"
        "www.looprails.ca"
      ];
      postRun = "${pkgs.docker}/bin/docker restart caddy-caddy-1";
      orderBefore = [ "container-services-caddy" ];
    };
  };
}
