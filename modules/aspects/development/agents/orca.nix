{
  den.aspects.development = {
    provides.to-hosts.darwin.homebrew = {
      taps = [ "stablyai/orca" ];
      # the full name is necessary: plain `orca` is a Plotly tool
      casks = [
        {
          name = "stablyai/orca/orca";
          trusted = true;
        }
      ];
    };

    # replace with pkgs.orca-ide after https://github.com/NixOS/nixpkgs/pull/591444
    homeManager =
      {
        lib,
        pkgs,
        sources,
        ...
      }:
      let
        pname = "orca-ide";
        inherit (sources.orca-linux) version src;
        contents = pkgs.appimageTools.extract { inherit pname version src; };

        orca = pkgs.appimageTools.wrapType2 {
          inherit pname version src;
          extraInstallCommands = ''
            install -Dm644 ${contents}/orca-ide.desktop -t $out/share/applications
            substituteInPlace $out/share/applications/orca-ide.desktop --replace-fail 'Exec=AppRun' 'Exec=orca-ide'
            cp -r ${contents}/usr/share/icons $out/share/
          '';
          meta = {
            license = lib.licenses.mit;
            mainProgram = "orca-ide";
          };
        };
      in
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ orca ];
      };
  };
}
