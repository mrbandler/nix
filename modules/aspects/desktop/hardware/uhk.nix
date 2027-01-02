{
  den.aspects.desktop.provides.uhk = {
    provides.to-hosts = {
      nixos.hardware.keyboard.uhk.enable = true;
      darwin.homebrew.casks = [ "uhk-agent" ];
    };

    homeManager =
      { lib, pkgs, ... }:
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.uhk-agent ];
      };
  };
}
