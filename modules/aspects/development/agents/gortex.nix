# never run gortex install or init: they overwrite settings.json
{
  den.aspects.development.homeManager =
    { lib, pkgs, ... }:
    let
      version = "0.64.12";
      assets = {
        aarch64-darwin = {
          name = "darwin_arm64";
          hash = "sha256-iLxI7UZd6MFSJ4sQIVauc1l8oHOg40Yz7SOlxPkWJic=";
        };
        x86_64-linux = {
          name = "linux_amd64";
          hash = "sha256-rZGAq/4KctfYkyfsirYqZxjBjxGrSpkzNhIYqkQmTYk=";
        };
      };
      asset = assets.${pkgs.stdenv.hostPlatform.system};

      gortex = pkgs.stdenvNoCC.mkDerivation {
        pname = "gortex";
        inherit version;
        src = pkgs.fetchurl {
          url = "https://github.com/zzet/gortex/releases/download/v${version}/gortex_${asset.name}.tar.gz";
          inherit (asset) hash;
        };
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
