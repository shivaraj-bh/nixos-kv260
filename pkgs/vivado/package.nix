{
  buildFHSEnv,
  callPackage,
  installerModules,
  unwrapped ? callPackage ./unwrapped.nix { inherit installerModules; },
}:
buildFHSEnv {
  pname = "vivado";
  inherit (unwrapped) version meta;
  runScript = "${unwrapped}/${unwrapped.version}/Vivado/bin/vivado";

  targetPkgs = pkgs: [
    pkgs.libtinfo
    (pkgs.libtinfo.override { ncurses = pkgs.ncurses5; })
    pkgs.libx11
    pkgs.zlib
    # vivado depends on more runtime dependencies. for a more comprehensive list, see: https://github.com/NixOS/nixpkgs/pull/573308
  ];

  passthru = { inherit unwrapped; };
}
