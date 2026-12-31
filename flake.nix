{
  outputs = { ... }: {
    overlays = {
      default = final: prev: {
        vivado = final.callPackage ./pkgs/vivado/package.nix {
          installerModules = [ "Install Devices for Kria SOMs and Starter Kits" ];
        };

        kv260-load-fpga = final.callPackage ./pkgs/kv260-load-fpga/package.nix { };

        kernelPackagesExtensions = prev.kernelPackagesExtensions ++ [
          (kernelPackages: _: {
            pwm-cadence = kernelPackages.callPackage ./pkgs/pwm-cadence/package.nix { };
            dtbocfg = kernelPackages.callPackage ./pkgs/dtbocfg/package.nix { };
          })
        ];
      };
    };
    nixosModules = {
      kv260-minimal = ./modules/kv260-minimal.nix;
      pwm-cadence = { config, ... }: {
        boot.extraModulePackages = [ config.boot.kernelPackages.pwm-cadence ];
      };
      dtbocfg = { config, ... }: {
        boot.extraModulePackages = [ config.boot.kernelPackages.dtbocfg ];
        boot.kernelModules = [ "dtbocfg" ];
      };
    };
  };
}
