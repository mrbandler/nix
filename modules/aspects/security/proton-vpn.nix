{
  den.aspects.security = {
    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.proton-vpn-cli ];
      };

    provides.to-hosts.darwin.homebrew.casks = [
      {
        name = "protonvpn";
        args.appdir = "/Applications";
      }
    ];
  };
}
