# Code graph for agents, as an MCP server only. Gortex's own installer adds
# hooks that deny Read and redirect Grep, Glob, Bash and Edit, and it writes the
# Nix-managed settings.json, so never run `gortex install` or `gortex init`.
{
  den.aspects.development.homeManager =
    { lib, pkgs, ... }:
    let
      version = "0.64.12";
      # not in nixpkgs; the release binaries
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

      # `gortex mcp` starts the daemon itself
      programs.claude-code.mcpServers.gortex = {
        command = lib.getExe gortex;
        args = [ "mcp" ];
      };
    };
}
