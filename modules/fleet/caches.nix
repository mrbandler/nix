let
  ownCache = {
    extra-substituters = [ "https://mrbandler.cachix.org" ];
    extra-trusted-public-keys = [
      "mrbandler.cachix.org-1:c8vkDjwmPK1VSMaLG9Qbu3J1tPX3mlmQagt5cOvrDCo="
    ];
  };
in
{
  flake-file.nixConfig = ownCache;

  den.default = {
    darwin.nix.settings = ownCache;
    nixos.nix.settings = ownCache;
  };
}
