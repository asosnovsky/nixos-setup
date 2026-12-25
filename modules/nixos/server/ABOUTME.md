# modules/nixos/server/

Opt-in server roles and self-hosted services for the homelab. `default.nix` imports every
subtree; each module/service is individually enabled — there is **no** single master server
switch, so a host only runs what it explicitly turns on.

## Structure

```
server/
├── default.nix    # imports everything below
├── admin.nix      # skyg.server.admin — www-data group/user for shared web data

├── timers.nix     # skyg.server.timers — generic attrset → systemd timer+oneshot service
├── github-runners.nix # skyg.nixos.server.githubRunners — one or more self-hosted
│                  #   GitHub runner pools, each in its own containers + cache dir.
│                  #   The Go build cache is cleared after each GC (nh-clean / nix-gc):
│                  #   cached programs point at glibc paths GC may delete.
│                  #   Work dir is /var/lib/github-runner-work/<runner> (disk), not
│                  #   /run (tmpfs eats MemoryMax). A daily timer restarts idle
│                  #   runners so the service wipes it.
├── acme/          # skyg.server.acme — Let's Encrypt certs via DNS-01 (lego), no internet exposure
├── arrs/          # *arr media-automation stack (prowlarr/sonarr/radarr) + postgres
├── dns/           # Local DNS resolver, certbot, local CA
├── k3s/           # Single-binary K3s cluster role
├── k8s/           # Full upstream Kubernetes (master/node)
├── portainer.nix  # skyg.nixos.server.portainer — Portainer server or Edge agent
└── services/      # Self-hosted apps (jellyfin, audiobookshelf, comfyui, ds4, colibri, ai…)
```

## Notable details

- **`timers.nix`** is a reusable helper: anything added to `skyg.server.timers.<name>`
  (with `script`, `OnCalendar`, `wantedBy`) becomes a systemd timer + oneshot service. Host
  files (e.g. `hosts/hl-minipc2.nix`'s scrypted-backups) use it for backups/auto-updates.
- No per-host Prometheus exporters: metrics are **pushed**. Every lab host runs
  `skyg-linux-tracker` and ships OTLP to the collector on bigbox2
  (`hosts/hl-bigbox2/services/otel-collector.nix`), which feeds Prometheus and Loki.
- Naming: this tree mostly uses the legacy `skyg.server.*` prefix for cross-cutting modules
  (admin/timers/arrs/dns) and `skyg.nixos.server.*` for the K3s/K8s roles and the
  service modules under `services/`.

| Structure    | Namespace                    | Notes                                                                                                                                                                       |
| ------------ | ---------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `timers.nix` | `skyg.server.timers`         | Generic attrset → timer + oneshot service                                                                                                                                   |

## Option Namespace

```
skyg.server.admin.enable          → admin.nix
skyg.nixos.server.githubRunners.* → github-runners.nix (pools.<name>.*, user/uid/gid)

skyg.server.timers.<name>         → timers.nix
skyg.server.acme.*                → acme/
skyg.server.arrs.*                → arrs/
skyg.server.dns.*                 → dns/
skyg.nixos.server.k3s.*           → k3s/
skyg.nixos.server.k8s.*           → k8s/
skyg.nixos.server.services.*      → services/
skyg.nixos.server.portainer.*     → portainer.nix
```

## Conventions

- Every role/service defaults to `false`; enable per-host in `hosts/<hostname>.nix`.
- Services that need ports should expose an `openFirewall` option rather than opening ports
  unconditionally. See `GUIDELINES.md` in this folder for the full service-authoring pattern.
