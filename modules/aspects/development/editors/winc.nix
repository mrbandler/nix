{
  den.aspects.development = {
    homeManager =
      {
        lib,
        pkgs,
        sources,
        ...
      }:
      let
        pname = "winc";
        inherit (sources.winc-linux) version src;
        contents = pkgs.appimageTools.extract { inherit pname version src; };
        winc = pkgs.appimageTools.wrapType2 {
          inherit pname version src;
          extraInstallCommands = ''
            mkdir -p $out/share
            cp -r ${contents}/usr/share/{applications,icons} $out/share/
          '';
          meta = {
            license = lib.licenses.gpl3Only;
            mainProgram = "winc";
          };
        };
      in
      {
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ winc ];
      };

    provides.to-hosts.darwin.homebrew.casks = [ "winc" ];
  };
}
