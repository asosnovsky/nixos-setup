{ config, lib, skyg-secrets, ... }:
let
  ports = {
    harmonia = 5000;
  };
  app = config.skyg.internalNetworkingMap.apps.nix-cache;
  appNetwork = config.skyg.internalNetworkingMap.appNetwork;
  prefix = lib.last (lib.splitString "/" appNetwork.subnet);
  lanIf = config.skyg.nixos.common.containers.networks.ipvlanLab.parent;
in
{
  age.secrets.nix-cache-key.file = skyg-secrets.nix-cache-key;

  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ config.age.secrets.nix-cache-key.path ];
    settings = {
      bind = "[::]:${toString ports.harmonia}";
      priority = 30;
      enable_compression = false;
    };
  };

  networking.networkmanager.ensureProfiles.profiles.lan = {
    connection = {
      id = "lan";
      type = "ethernet";
      interface-name = lanIf;
      autoconnect = true;
      autoconnect-priority = 100;
    };
    ipv4 = {
      method = "auto";
      address1 = "${app.ip}/${prefix}";
    };
    ipv6.method = "auto";
  };

  networking.firewall.allowedTCPPorts = [ ports.harmonia ];
}
