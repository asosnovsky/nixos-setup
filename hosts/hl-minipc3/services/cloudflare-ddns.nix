{ config, ... }:
{
  # Keeps these names pointed at our public IPv4. Missing records get created.
  services.cloudflare-ddns = {
    enable = true;
    # Shared with ACME (declared in ./acme.nix); reads CLOUDFLARE_API_TOKEN.
    credentialsFile = config.age.secrets.cloudflare-dns.path;
    provider.ipv6 = "none";
    domains = [
      "*.sosnovsky.ca"
      "*.home.sosnovsky.ca"
      "home.sosnovsky.ca"
      "*.skyg.ca"
      "looprails.io"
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
  };
}
