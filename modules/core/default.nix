{ lib, herdr, flox, skygqts, hermenix, ... }:
{
  imports = [
    ./user.nix
    ./nix-substituters.nix
    ./lab-ca.nix
    ./remote-builders.nix
  ];
  options = {
    skyg.rootDir = lib.mkOption {
      type = lib.types.path;
      description = "Top-level path of the nixos-setup repo (set by the flake).";
    };
    skyg.configsDir = lib.mkOption {
      type = lib.types.path;
      description = "Path to the configs directory (set by the flake).";
    };
  };
  config = {
    nixpkgs.overlays = [
      (final: _prev: {
        # colibrì (JustVugg/colibri) — GLM-5.2/OLMoE local inference, see pkgs/colibri.
        colibri = final.callPackage ../../pkgs/colibri { };
        colibri-rocm = final.callPackage ../../pkgs/colibri { backend = "rocm"; };
        # llama.cpp v0.8.0 with DFlash2 speculative decoding, see pkgs/llama-cpp.
        llama-cpp-halo = final.callPackage ../../pkgs/llama-cpp { };
        llama-cpp-halo-cpu = final.callPackage ../../pkgs/llama-cpp { backend = "cpu"; };
        llama-cpp-cuda = final.callPackage ../../pkgs/llama-cpp { backend = "cuda"; };
        # Touchscreen gesture bridge for niri, see pkgs/niri-touchscreen-gestures.
        niri-touchscreen-gestures = final.callPackage ../../pkgs/niri-touchscreen-gestures { };
        # Buzz Desktop AppImage wrapper, see pkgs/buzz-desktop.
        buzz-desktop = final.callPackage ../../pkgs/buzz-desktop { };
        # Buzz CLI (`buzz`), built from source, see pkgs/buzz-cli.
        buzz-cli = final.callPackage ../../pkgs/buzz-cli { };
        # Delta Editor (Zed Industries) prebuilt tarball, see pkgs/delta-editor.
        delta-editor = final.callPackage ../../pkgs/delta-editor { };
        # Grok Bot desktop agent (.deb + electron_43-bin), see pkgs/grok-bot.
        grok-bot = final.callPackage ../../pkgs/grok-bot { };
        # Command Code (commandcode.ai) CLI from npm, see pkgs/command-code.
        command-code = final.callPackage ../../pkgs/command-code { };

        # herdr (herdrdev/herdr) — see flake.nix input.
        herdr = herdr.packages.${final.stdenv.hostPlatform.system}.default;
        # flox (flox/flox) — see flake.nix input.
        flox_dev = flox.packages.${final.stdenv.hostPlatform.system}.default;
        skygqts = skygqts.packages.${final.stdenv.hostPlatform.system}.default;
        # hermenix CLI (setup/migrate/remote) — see flake.nix input.
        hermenix = hermenix.packages.${final.stdenv.hostPlatform.system}.hermenix;
      })
      (final: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (pyFinal: pyPrev: {
            pipx = pyPrev.pipx.overrideAttrs (_: { doInstallCheck = false; });
          })
        ];
      })
    ];
  };
}
