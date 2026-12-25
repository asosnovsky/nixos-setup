{ pkgs, skyg-secrets, ... }:
{
  skyg.nixos.server.githubRunners = {
    enable = true;

    pools.looprails = {
      enable = true;
      url = "https://github.com/SkyG-Org/Looprails";
      tokenSecretFile = skyg-secrets.github-looprail-runner-token-minipc2;
      count = 2;
      labels = [ "minipc2" "nixos" "go" ];
      packages = [ pkgs.go ];
    };
  };
}
