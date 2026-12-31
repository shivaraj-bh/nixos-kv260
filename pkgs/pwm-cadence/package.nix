# TODO: Remove this package once our kernel provides the upstream Cadence TTC PWM driver.
# https://lore.kernel.org/linux-pwm/20261007-cadence-ttc-pwm-v1-0-52a95a8d98b1@amd.com/T/
{
  lib,
  stdenv,
  fetchurl,
  kernel,
  kernelModuleMakeFlags,
}:
stdenv.mkDerivation {
  pname = "pwm-cadence";
  version = "6.12-2025.1";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/Xilinx/linux-xlnx/0a0f70e531c7c36d7ab42b374286b67b9fc2c660/drivers/pwm/pwm-cadence.c";
    hash = "sha256-lJTtyAFgSL5Eb1pYdw0IHDRInGcM4yzeQ58T8HfqEJQ=";
  };

  unpackCmd = ''install -Dm644 "$curSrc" source/pwm-cadence.c'';
  preBuild = ''echo 'obj-m := pwm-cadence.o' > Kbuild'';

  nativeBuildInputs = kernel.moduleBuildDependencies;
  makeFlags = kernelModuleMakeFlags ++ [
    "--directory=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "M=$(PWD)"
    "INSTALL_MOD_PATH=${placeholder "out"}"
  ];

  installTargets = [ "modules_install" ];

  meta = {
    description = "Cadence TTC PWM driver";
    homepage = "https://github.com/Xilinx/linux-xlnx";
    license = lib.licenses.gpl2Only;
    platforms = [ "aarch64-linux" ];
  };
 
}
