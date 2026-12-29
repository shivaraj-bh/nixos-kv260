{
  outputs = { ... }: {
    overlays = {
      default = final: prev: {
        vivado = final.callPackage ./pkgs/vivado/package.nix {
          installerModules = [ "Install Devices for Kria SOMs and Starter Kits" ];
        };
      };
    };
    nixosModules = {
      kv260-minimal = ./modules/kv260-minimal.nix;
    };
  };
}
