# gives every home-manager module a `sources` argument: the vendor downloads
# that nvfetcher.toml declares and nvfetcher writes to _sources/
{
  den.default.homeManager =
    { pkgs, ... }:
    {
      _module.args.sources = pkgs.callPackage ./_sources/generated.nix { };
    };
}
