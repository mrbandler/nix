{
  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.protonmail-bridge-gui ];
      };

    provides.to-hosts.darwin.homebrew.casks = [ "proton-mail-bridge" ];
  };
}
