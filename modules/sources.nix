{
  den.default.homeManager =
    { pkgs, ... }:
    {
      _module.args.sources = pkgs.callPackage ./_sources/generated.nix { };
    };
}
