{ pkgs, skyg-secrets, ... }:
{
  skyg.nixos.server.githubRunners = {
    enable = true;

    pools.skyg = {
      enable = true;
      url = "https://github.com/SkyG-Org";
      tokenSecretFile = skyg-secrets.github-runner-token-fws1;
      count = 4;
      labels = [ "fws1" "nixos" "go" ];
      packages = [ pkgs.go ];
    };

    pools.looprails = {
      enable = true;
      url = "https://github.com/SkyG-Org/Looprails";
      tokenSecretFile = skyg-secrets.github-looprail-runner-token-fws1;
      count = 4;
      labels = [ "fws1" "nixos" "go" ];
      packages = [ pkgs.go ];
    };
  };
}
