# never run gortex install or init: they overwrite settings.json
{
  den.aspects.development.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      source = if pkgs.stdenv.hostPlatform.isLinux then sources.gortex-linux else sources.gortex-darwin;

      gortex = pkgs.stdenvNoCC.mkDerivation {
        pname = "gortex";
        inherit (source) version src;
        sourceRoot = ".";
        installPhase = ''
          install -Dm755 gortex $out/bin/gortex
        '';
        meta = {
          license = lib.licenses.asl20;
          mainProgram = "gortex";
        };
      };
    in
    {
      home.packages = [ gortex ];

      programs.claude-code.mcpServers.gortex = {
        command = lib.getExe gortex;
        args = [ "mcp" ];
      };
    };
}
