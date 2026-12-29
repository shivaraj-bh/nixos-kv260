{
  buildFHSEnv,
  lib,
  installerModules,
  requireFile,
  stdenvNoCC,
  writableTmpDirAsHomeHook,
}:
assert lib.assertMsg (installerModules != [ ]) ''
  This package disables all optional modules before applying your selection.
  Specify at least one device family in `installerModules`.
'';
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "vivado-unwrapped";
  version = "2025.1";
  src = requireFile rec {
    name = "FPGAs_AdaptiveSoCs_Unified_SDI_${finalAttrs.version}_0530_0145.tar";
    hash = "sha256-9LASrgJAzRczREYpaXxg9qwVmP9SwMYDwrUyWK1SMqw=";
    url = "https://www.xilinx.com/support/download/index.html/content/xilinx/en/downloadNav/vivado-design-tools/2025-1.html";
    message = ''
      Download the Vivado ${finalAttrs.version} SFD archive from ${url}
      In the download directory on the build host, run
        nix-store --add-fixed sha256 ${name}
      Allow another 165 GiB for extraction and installation.
    '';
  };
  
  nativeBuildInputs = [
    writableTmpDirAsHomeHook
    (buildFHSEnv { name = "vivado-installer"; }) ];

  buildCommand = ''
    tar -xf "$src" --strip-components=1

    JAVA_TOOL_OPTIONS="-Duser.home=$HOME" vivado-installer ./xsetup \
      --batch ConfigGen --product Vivado --edition 'Vivado ML Standard'
    config="$HOME/.Xilinx/install_config.txt"
    sed -i -e "s|^Destination=.*|Destination=$out|" -e '/^Modules=/s/:1/:0/g' "$config"
    for module in ${lib.escapeShellArgs installerModules}; do
      key=",$module"
      if grep -Fq "Modules=$module:" "$config"; then key="Modules=$module"; fi
      substituteInPlace "$config" --replace-fail "$key:0" "$key:1"
    done

    vivado-installer ./xsetup --agree XilinxEULA,3rdPartyEULA \
      --batch Install --config "$config"
  '';

  meta = {
    description = "FPGA design and simulation suite from AMD";
        homepage = "https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
