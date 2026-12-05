{ pkgs, unstablePkgs, myPkgs, looprail, ... }:
{
  environment.systemPackages =
    (with pkgs; [
      rustc
      go
      pipx
      uv
      zed-editor
      nix-prefetch
      herdr
      mangohud
      unstablePkgs.ollama-rocm
      unstablePkgs.grok-build
      unstablePkgs.goose-cli
      lmstudio
      signal-cli
      blueman
      unstablePkgs.devenv

      unstablePkgs.grok-build
      unstablePkgs.pi-coding-agent
      unstablePkgs.goose-cli
      unstablePkgs.claude-agent-acp
      unstablePkgs.claude-code
      unstablePkgs.opencode
      command-code
      looprail.packages.${pkgs.stdenv.hostPlatform.system}.looprail
    ])
    ++ [ myPkgs.ds4-rocm ];
}
