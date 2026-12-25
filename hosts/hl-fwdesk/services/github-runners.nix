{ pkgs, skyg-secrets, ... }:
{
  skyg.nixos.server.githubRunners = {
    enable = true;

    pools.looprails = {
      enable = true;
      url = "https://github.com/SkyG-Org/Looprails";
      tokenSecretFile = skyg-secrets.github-looprail-runner-token-fwdesk;
      count = 4;
      labels = [ "fwdesk" "nixos" "go" ];
      packages = [ pkgs.go ];
    };
  };
}
