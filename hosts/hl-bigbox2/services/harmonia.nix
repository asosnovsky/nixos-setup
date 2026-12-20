{ config, lib, pkgs, skyg-secrets, ... }:
let
  ports = {
    harmonia = 5000;
  };
  app = config.skyg.internalNetworkingMap.apps.nix-cache;
  appNetwork = config.skyg.internalNetworkingMap.appNetwork;
  prefix = lib.last (lib.splitString "/" appNetwork.subnet);
  lanIf = config.skyg.nixos.common.containers.networks.ipvlanLab.parent;
  addCacheIp = pkgs.writeShellScript "nix-cache-ip" ''
    ${pkgs.iproute2}/bin/ip addr replace ${app.ip}/${prefix} dev ${lanIf}
  '';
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

  systemd.services.nix-cache-ip = {
    description = "Add the Nix cache LAN address";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = addCacheIp;
    };
  };
  # ...and again whenever NetworkManager brings the link back up.
  networking.networkmanager.dispatcherScripts = [{
    type = "basic";
    source = pkgs.writeShellScript "nix-cache-ip-hook" ''
      if [ "$1" = "${lanIf}" ] && [ "$2" = "up" ]; then
        ${addCacheIp}
      fi
    '';
  }];

  networking.firewall.allowedTCPPorts = [ ports.harmonia ];
}
