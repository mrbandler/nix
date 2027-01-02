{
  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.capacities ];
      };

    provides.to-hosts.darwin.homebrew.casks = [ "capacities" ];
  };
}
