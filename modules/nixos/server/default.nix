{ ... }:
{
  imports = [

    ./admin.nix
    ./acme
    ./arrs
    ./k8s
    ./k3s
    ./services
    ./timers.nix
    ./dns
    ./github-runners.nix
    ./portainer.nix
  ];
}
