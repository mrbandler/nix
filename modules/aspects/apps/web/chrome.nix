{
  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.google-chrome;
      };

    provides.to-hosts.darwin.homebrew.casks = [
      {
        name = "google-chrome";
        args.appdir = "/Applications";
      }
    ];
  };
}
