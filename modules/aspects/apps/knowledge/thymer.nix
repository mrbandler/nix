# no cask and not in nixpkgs: package the vendor builds
{
  den.aspects.apps.homeManager =
    { lib, pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin system;

      version = "1.0.20";
      cliVersion = "0.4.0-202605271535";

      assets = {
        aarch64-darwin = {
          app = {
            name = "Thymer-${version}-arm64.dmg";
            hash = "sha256-ye+PNRNUgZbU2pqphN3NpFrTH88wHER3EaTEz4VgHrA=";
          };
          cli = {
            name = "mac-arm64";
            hash = "sha256-XryMxCLc9Ps9Wawa0kS4KPavIzbQqdEAYfa1RVPONeA=";
          };
        };
        x86_64-linux = {
          app = {
            name = "Thymer-${version}.AppImage";
            hash = "sha256-Lf3q1nw8BdJR7G5BIBNmfzBLDiEI7dMqUyx2g0xNWgQ=";
          };
          cli = {
            name = "linux-amd64";
            hash = "sha256-0ng0HMLIY+bsoNdlwkR3zsUvrZ6E4/wSpjF9oz93TzQ=";
          };
        };
      };
      asset = assets.${system};

      src = pkgs.fetchurl {
        url = "https://updates.thymer.com/desktop/${asset.app.name}";
        inherit (asset.app) hash;
      };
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
        version = cliVersion;
        src = pkgs.fetchurl {
          url = "https://thymer.com/assets/downloads/cli/thymercli-${cliVersion}-${asset.cli.name}";
          inherit (asset.cli) hash;
        };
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
