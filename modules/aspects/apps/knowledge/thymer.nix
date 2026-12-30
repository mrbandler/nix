# no cask and not in nixpkgs: package the vendor builds
{
  den.aspects.apps.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin;

      app = if isDarwin then sources.thymer-darwin else sources.thymer-linux;
      cliSource = if isDarwin then sources.thymercli-darwin else sources.thymercli-linux;

      inherit (app) version src;
      meta = {
        license = lib.licenses.unfree;
        mainProgram = "thymer";
      };

      darwinApp = pkgs.stdenvNoCC.mkDerivation {
        pname = "thymer";
        inherit version src meta;
        nativeBuildInputs = [ pkgs._7zz ];
        sourceRoot = ".";
        # any change to the bundle breaks the vendor signature
        dontFixup = true;
        installPhase = ''
          mkdir -p $out/Applications
          cp -R "$(find . -maxdepth 2 -name Thymer.app)" $out/Applications/
        '';
      };

      linuxApp =
        let
          contents = pkgs.appimageTools.extract {
            pname = "thymer";
            inherit version src;
          };
        in
        pkgs.appimageTools.wrapType2 {
          pname = "thymer";
          inherit version src meta;
          extraInstallCommands = ''
            install -Dm644 ${contents}/thymer.desktop -t $out/share/applications
            substituteInPlace $out/share/applications/thymer.desktop --replace-fail 'Exec=AppRun' 'Exec=thymer'
            cp -r ${contents}/usr/share/icons $out/share/
          '';
        };

      # the source on GitHub is older than this release
      cli = pkgs.stdenvNoCC.mkDerivation {
        pname = "thymercli";
        inherit (cliSource) version src;
        dontUnpack = true;
        dontFixup = true;
        installPhase = ''
          install -Dm755 $src $out/bin/thymercli
        '';
        meta = {
          license = lib.licenses.mit;
          mainProgram = "thymercli";
        };
      };
    in
    {
      home.packages = [
        (if isDarwin then darwinApp else linuxApp)
        cli
      ];
    };
}
