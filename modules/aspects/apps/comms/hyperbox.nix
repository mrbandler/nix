# the flake builds for Linux only; macOS gets the vendor's cask
{ inputs, ... }:
{
  flake-file.inputs.hyperbox = {
    url = "github:daedlock/hyperbox";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      let
        inherit (pkgs.stdenv.hostPlatform) isLinux system;
      in
      {
        home.packages = lib.optionals isLinux [ inputs.hyperbox.packages.${system}.default ];
      };

    provides.to-hosts.darwin.homebrew = {
      taps = [ "daedlock/tap" ];
      casks = [
        {
          name = "daedlock/tap/hyperbox";
          trusted = true;
        }
      ];
    };
  };
}
