{ config, lib, pkgs, ... }:
let
  cfg = config.skyg.nixos.server.githubRunners;
  stateVersion = config.system.stateVersion;

  enabledPools = lib.filterAttrs (_: pool: pool.enable) cfg.pools;

  # Go caches built programs, and they point at the glibc they were linked
  # with. After GC deletes that glibc they fail to start, so clear the build
  # cache whenever GC runs.
  clearGoBuildCaches = pkgs.writeShellScript "clear-github-runner-go-build-caches" ''
    for dir in ${lib.escapeShellArgs (lib.mapAttrsToList (_: pool: "${pool.cacheDir}/build") enabledPools)}; do
      [ -d "$dir" ] && ${pkgs.findutils}/bin/find "$dir" -mindepth 1 -delete
    done
    exit 0
  '';

  poolType = lib.types.submodule ({ name, ... }: {
    options = {
      enable = lib.mkEnableOption "this GitHub runner pool";

      url = lib.mkOption {
        type = lib.types.str;
        example = "https://github.com/SkyG-Org";
        description = "GitHub org or repo URL the runners register against.";
      };

      tokenSecretFile = lib.mkOption {
        type = lib.types.path;
        description = ''
          agenix .age file containing the runner registration token.
          Declared automatically as age.secrets.github-runner-token-<name>.
        '';
      };

      count = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Number of runner containers in this pool.";
      };

      labels = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "nixos" "go" ];
        description = "Extra labels attached to every runner in the pool.";
      };

      packages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        example = [ pkgs.go ];
        description = "Extra packages available inside the runner containers.";
      };

      cacheDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/cache/github-runners/${name}/go";
        description = "Host directory bind-mounted at /var/cache/go in each container.";
      };

      credentialsDir = lib.mkOption {
        type = lib.types.str;
        default = "/run/github-runner-registration/${name}";
        description = "Runtime directory holding this pool's decrypted token.";
      };

      container = {
        memoryLow = lib.mkOption {
          type = lib.types.str;
          default = "4G";
          description = "systemd MemoryLow for each container.";
        };
        memoryMax = lib.mkOption {
          type = lib.types.str;
          default = "8G";
          description = "systemd MemoryMax for each container.";
        };
        cpuQuota = lib.mkOption {
          type = lib.types.str;
          default = "200%";
          description = "systemd CPUQuota for each container.";
        };
      };
    };
  });
in
{
  options.skyg.nixos.server.githubRunners = {
    enable = lib.mkEnableOption "self-hosted GitHub Actions runners";

    user = lib.mkOption {
      type = lib.types.str;
      default = "github-runner";
      description = "System user shared by every runner pool on the host.";
    };

    uid = lib.mkOption {
      type = lib.types.int;
      default = 915;
      description = "uid of the shared runner user.";
    };

    gid = lib.mkOption {
      type = lib.types.int;
      default = 915;
      description = "gid of the shared runner group.";
    };

    pools = lib.mkOption {
      type = lib.types.attrsOf poolType;
      default = { };
      description = ''
        Runner pools, keyed by name. Each pool registers a separate org/repo
        against its own token and runs in its own containers and cache dir.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          lib.length (lib.unique (lib.mapAttrsToList (_: pool: pool.cacheDir) enabledPools))
          == lib.length (lib.attrValues enabledPools);
        message = "skyg.nixos.server.githubRunners: every pool needs a unique cacheDir.";
      }
      {
        assertion =
          lib.length (lib.unique (lib.mapAttrsToList (_: pool: pool.credentialsDir) enabledPools))
          == lib.length (lib.attrValues enabledPools);
        message = "skyg.nixos.server.githubRunners: every pool needs a unique credentialsDir.";
      }
    ];

    users.users.${cfg.user} = {
      uid = cfg.uid;
      isSystemUser = true;
      group = cfg.user;
    };
    users.groups.${cfg.user}.gid = cfg.gid;

    age.secrets = lib.mkMerge (lib.mapAttrsToList
      (name: pool: {
        "github-runner-token-${name}" = {
          file = pool.tokenSecretFile;
          path = "${pool.credentialsDir}/token";
          # Containers mount this directory and must see token rotations.
          symlink = false;
          mode = "0400";
        };
      })
      enabledPools);

    systemd.tmpfiles.rules = lib.concatMap
      (name:
        let pool = enabledPools.${name}; in [
          "d ${pool.credentialsDir} 0700 root root -"
          "d ${pool.cacheDir} 0755 root root -"
          "d ${pool.cacheDir}/build 0700 ${cfg.user} ${cfg.user} -"
          "d ${pool.cacheDir}/mod 0700 ${cfg.user} ${cfg.user} -"
        ])
      (lib.attrNames enabledPools);

    systemd.services = lib.mkMerge ((lib.mapAttrsToList
      (name: pool:
        lib.genAttrs
          (map (i: "container@${name}-runner-${toString i}") (lib.range 1 pool.count))
          (_: {
            serviceConfig = {
              MemoryLow = pool.container.memoryLow;
              MemoryMax = pool.container.memoryMax;
              CPUQuota = pool.container.cpuQuota;
            };
          })
      )
      enabledPools) ++ [
      (lib.mkIf config.programs.nh.clean.enable {
        nh-clean.serviceConfig.ExecStartPost = [ "${clearGoBuildCaches}" ];
      })
      (lib.mkIf config.nix.gc.automatic {
        nix-gc.serviceConfig.ExecStartPost = [ "${clearGoBuildCaches}" ];
      })
    ]);

    containers = lib.listToAttrs (lib.concatMap
      (name:
        let pool = enabledPools.${name}; in
        map
          (i:
            let
              runner = "${name}-runner-${toString i}";
              runnerName = "runner-${toString i}";
              # On disk, not /run: /run is tmpfs and counts against MemoryMax.
              workDir = "/var/lib/github-runner-work/${runnerName}";
            in
            {
              name = runner;
              value = {
                autoStart = true;
                bindMounts = {
                  "${pool.credentialsDir}".isReadOnly = true;
                  "/var/cache/go" = {
                    hostPath = pool.cacheDir;
                    isReadOnly = false;
                  };
                };

                config = { pkgs, ... }: {
                  system.stateVersion = stateVersion;
                  users.users.${cfg.user} = {
                    uid = cfg.uid;
                    isSystemUser = true;
                    group = cfg.user;
                  };
                  users.groups.${cfg.user}.gid = cfg.gid;
                  nix.settings.experimental-features = [ "nix-command" "flakes" ];

                  systemd.tmpfiles.rules = [
                    "d ${workDir} 0700 ${cfg.user} ${cfg.user} -"
                  ];

                  # The runner wipes workDir on start. Restart it daily when
                  # no job is running, so old checkouts don't pile up.
                  systemd.services."github-runner-clean-${runnerName}" = {
                    description = "Clean ${runnerName} work dir when idle";
                    path = [ pkgs.procps pkgs.systemd ];
                    script = ''
                      if pgrep -f Runner.Worker >/dev/null; then
                        echo "job running, skipping"
                        exit 0
                      fi
                      systemctl restart github-runner-${runnerName}.service
                    '';
                    serviceConfig.Type = "oneshot";
                  };
                  systemd.timers."github-runner-clean-${runnerName}" = {
                    wantedBy = [ "timers.target" ];
                    timerConfig = {
                      OnCalendar = "*-*-* 04:00:00";
                      RandomizedDelaySec = "30m";
                      Persistent = true;
                    };
                  };

                  services.github-runners.${runnerName} = {
                    enable = true;
                    name = runnerName;
                    inherit workDir;
                    replace = true;
                    url = pool.url;
                    tokenFile = "${pool.credentialsDir}/token";
                    user = cfg.user;
                    group = cfg.user;
                    extraLabels = pool.labels;
                    extraPackages = pool.packages;
                    extraEnvironment = {
                      NIX_REMOTE = "daemon";
                      GOCACHE = "/var/cache/go/build";
                      GOMODCACHE = "/var/cache/go/mod";
                    };
                    serviceOverrides.ReadWritePaths = [ "/var/cache/go" ];
                  };
                };
              };
            })
          (lib.range 1 pool.count))
      (lib.attrNames enabledPools));
  };
}
