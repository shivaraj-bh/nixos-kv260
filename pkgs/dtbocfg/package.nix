{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
}:
stdenv.mkDerivation {
  pname = "dtbocfg";
  version = "0.1.1-unstable-2024-12-01";

  src = fetchFromGitHub {
    owner = "ikwzm";
    repo = "dtbocfg";
    rev = "06207c67bac6978a997b37d6e8843504d6f70a4b";
    hash = "sha256-HSiFDFg9dZmLga8uLCBT55hI1pVPiryOs1QdM7jbZ4E=";
  };

  # TODO: upstream it
  # LLM said that each failed attempt to load the bitstream leaks memory
  patches = [ ./release-failed-overlay.patch ];

  nativeBuildInputs = kernel.moduleBuildDependencies;
  makeFlags = kernelModuleMakeFlags ++ [
    "KERNEL_SRC=$(KBUILD_OUTPUT)"
    "INSTALL_MOD_PATH=${placeholder "out"}"
  ];

  installTargets = [ "modules_install" ];

  meta = {
    description = "Configfs frontend for runtime device-tree overlays";
    homepage = "https://github.com/ikwzm/dtbocfg";
    license = with lib.licenses; [
      bsd2
      gpl2Only
    ];
    platforms = lib.platforms.linux;
  };
}
