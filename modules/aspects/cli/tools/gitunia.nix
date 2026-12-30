# on trial next to lazygit; not in nixpkgs
{
  den.aspects.cli.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isLinux;

      source = if isLinux then sources.gitunia-linux else sources.gitunia-darwin;

      gitunia = pkgs.stdenvNoCC.mkDerivation {
        pname = "gitunia";
        inherit (source) version src;
        nativeBuildInputs = lib.optionals isLinux [ pkgs.autoPatchelfHook ];
        # .NET loads OpenSSL at run time, so the linker does not list it
        runtimeDependencies = lib.optionals isLinux [ (lib.getLib pkgs.openssl) ];
        dontStrip = true;
        installPhase = ''
          install -Dm755 gitunia $out/bin/gitunia
        '';
        meta = {
          license = lib.licenses.mit;
          mainProgram = "gitunia";
        };
      };
    in
    {
      home.packages = [ gitunia ];
    };
}
