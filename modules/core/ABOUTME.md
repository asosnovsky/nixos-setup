# modules/core/

Base configuration imported by **every** host via
`modules/main.nix`. This is where the primary user, Nix binary caches, distributed builds,
and a couple of nixpkgs overlays/workarounds live.

## Files

```
core/
├── default.nix          # Entry point: imports the files below + overlays
├── remote-builders.nix  # bigbox1 + fwdesk as remote builders: key, pinned host keys, access
├── user.nix             # skyg.user.* — options for the main user
├── nix-substituters.nix # skyg.core.substituters.* — binary caches & trusted keys
└── lab-ca.nix           # Fleet-wide trust of the lab internal CA (configs/pki/lab-ca.crt)
```

## What lives here

- **Overlays** (`default.nix`): exposes the `pkgs/` packages — `colibri` (+`colibri-rocm`), `llama-cpp-halo` (+ cpu/cuda), `niri-touchscreen-gestures`,
  `buzz-desktop`, `buzz-cli`, `delta-editor`, `grok-bot` — plus flake inputs `herdr`, `flox_dev`, `skygqts`, `hermenix`. Also patches `python3Packages.pipx` to skip its flaky install check on nixpkgs 26.05.
- **Distributed builds** (`remote-builders.nix`): registers `bigbox1.lab.internal` and
  `fwdesk.lab.internal` as remote build machines and enables `builders-use-substitutes`.
  The nix-daemon logs in as root with its own key, `/etc/nix/builder_ed25519`, made once
  per client by hand (not in the repo). The builders' host keys are pinned from
  `nixos/common/diagnix/hosts.nix`. Each client's public key goes in `clientKeys`; the
  builders accept those only for `nix-daemon --stdio`. A client without the key falls
  back to building locally.
- **User** (`user.nix`): defines `skyg.user.{enable,name,fullName,email,extraGitConfigs}`.
  It only declares the options; `skyg.user.enable` is applied by
  `nixos/common/user-env/` (shell and CLI setup for the user and root).
- **Substituters** (`nix-substituters.nix`): the standing list of caches (the lab cache at
  `nix-cache.app.internal:5000`, harmonia on `bigbox2`, cache.nixos.org, cachix caches for cuda/ai/noctalia/hyprland,
  flox, devenv) and the trusted public keys. Extra entries can be appended per-host via
  `skyg.core.substituters.{urls,keys}`. Also sets `http-connections = 8` and
  `download-attempts = 10` so flaky links (Wi-Fi) don't disable cache.nixos.org mid-build,
  `connect-timeout = 5` so a cache that is down costs seconds, and
  `narinfo-cache-negative-ttl = 60` so fresh pushes are seen quickly.
- **Lab CA trust** (`lab-ca.nix`): adds `configs/pki/lab-ca.crt` to
  `security.pki.certificateFiles` so every machine trusts the lab internal CA
  (created by `skyg ca init`, see `configs/pki/ABOUTME.md`). Eval fails if the
  cert file is missing — run `skyg ca init` before the first rebuild.

## Option Namespace

```
skyg.user.*                  → user.nix
skyg.core.substituters.*     → nix-substituters.nix
```

## Conventions

- `skyg.user.enable` turns on the shell setup and asserts that `name`, `fullName`, and
  `email` are non-empty.
- Cache URLs/keys here are global defaults; add host-specific caches through the
  `skyg.core.substituters.{urls,keys}` options rather than editing this file.
