{
  den.aspects.apps.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      vendorSignedQuest = pkgs.stdenvNoCC.mkDerivation {
        pname = "quest";
        inherit (sources.quest) version src;
        nativeBuildInputs = [ pkgs._7zz ];
        sourceRoot = ".";
        dontFixup = true;
        installPhase = ''
          mkdir -p $out/Applications
          cp -R "$(find . -maxdepth 2 -name Quest.app)" $out/Applications/
        '';
        meta.license = lib.licenses.unfree;
      };
    in
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ vendorSignedQuest ];
    };
}
