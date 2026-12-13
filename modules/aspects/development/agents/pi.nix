{
  den.aspects.development.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.pi-coding-agent ];
    };
}
