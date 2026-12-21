{ lib, config, ... }:
{
  assertions = [
    {
      assertion = lib.versionAtLeast config.boot.kernelPackages.kernel.version "6.18";
      message = "U-boot's MAC handoff isnt supported due to missing ethernet alias in the kv260 device tree for kernels before 6.18";
    }
  ];
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
  boot.loader = {
    grub.enable = lib.mkDefault false; # kv260 boot firmware includes u-boot. assuming nixos-minimal profile is used.
    generic-extlinux-compatible.enable = lib.mkDefault true;
  };

  hardware.deviceTree = {
    enable = lib.mkDefault true;
    name = lib.mkDefault "xilinx/zynqmp-smk-k26-revA-sck-kv-g-revB.dtb";
    filter = lib.mkDefault (builtins.baseNameOf config.hardware.deviceTree.name); # config.hardware.deviceTree.package went from 117MiB to 56KiB
  };
}
