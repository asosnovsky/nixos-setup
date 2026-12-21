{ config, lib, ... }:
let
  lab = import ../nixos/common/diagnix/hosts.nix;
  builderKey = "/etc/nix/builder_ed25519";
  clientKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOb9dATJuqUfZTNgaYCNItYyje4BFssH6CYMuR11sFUH nix-builder@fwbook"
  ];
  builders = {
    hl-bigbox1 = { maxJobs = 25; speedFactor = 2; };
    hl-fwdesk = { maxJobs = 50; speedFactor = 4; };
  };
  isBuilder = builders ? ${config.networking.hostName};
in
{
  config = {
    nix.buildMachines = lib.mapAttrsToList
      (name: b: {
        hostName = "root@${lab.hosts.${name}.address}";
        sshKey = builderKey;
        systems = [ "x86_64-linux" "aarch64-linux" ];
        protocol = "ssh-ng";
        inherit (b) maxJobs speedFactor;
        supportedFeatures = [
          "nixos-test"
          "benchmark"
          "big-parallel"
          "kvm"
        ];
        mandatoryFeatures = [ ];
      })
      builders;
    nix.distributedBuilds = true;
    nix.settings.builders-use-substitutes = true;

    programs.ssh.knownHosts = lib.mapAttrs'
      (name: _: lib.nameValuePair "builder-${name}" {
        hostNames = [ lab.hosts.${name}.address ];
        publicKey = lab.hosts.${name}.hostKey;
      })
      builders;

    users.users.root.openssh.authorizedKeys.keys = lib.mkIf isBuilder
      (map (k: ''command="nix-daemon --stdio",restrict ${k}'') clientKeys);
  };
}
