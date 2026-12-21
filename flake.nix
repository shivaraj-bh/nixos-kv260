{
  outputs = { ... }: {
    nixosModules = {
      kv260-minimal = ./modules/kv260-minimal.nix;
    };
  };
}
