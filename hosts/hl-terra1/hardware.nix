{ lib, pkgs, ... }:
{
  # The disk LED driver's installer copies the .ko without running Kbuild's signing step.
  options.boot.extraModulePackages = lib.mkOption {
    apply = map (pkg:
      if lib.getName pkg == "hddled_tmj33" then
        pkg.overrideAttrs
          (old: {
            postFixup = (old.postFixup or "") + ''
              ${lib.getExe pkgs.buildPackages.kmodigest} "$out"/lib/modules/*/kernel/drivers/misc/hddled_tmj33.ko
            '';
          })
      else pkg);
  };

  config.nixpkgs.overlays = [
    (_: prev: {
      linuxPackages = prev.linuxPackages.extend (_: kernelPackages: {
        # Prefer the external driver for the IT8613E fan controller.
        it87 = lib.hiPrio kernelPackages.it87;
      });
    })
  ];
}
