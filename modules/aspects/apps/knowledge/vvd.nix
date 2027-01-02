{
  den.aspects.apps.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      vendorSignedVvd = pkgs.stdenvNoCC.mkDerivation {
        pname = "vvd";
        inherit (sources.vvd) version src;
        nativeBuildInputs = [ pkgs._7zz ];
        sourceRoot = ".";
        dontFixup = true;
        installPhase = ''
          mkdir -p $out/Applications
          cp -R "$(find . -maxdepth 2 -name vvd.app)" $out/Applications/
        '';
        meta.license = lib.licenses.unfree;
      };
    in
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ vendorSignedVvd ];
    };
}
