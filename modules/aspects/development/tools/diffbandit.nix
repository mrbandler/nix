{
  den.aspects.development.homeManager =
    {
      lib,
      pkgs,
      sources,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isLinux;

      source = if isLinux then sources.diffbandit-linux else sources.diffbandit-darwin;

      diffbandit = pkgs.stdenvNoCC.mkDerivation {
        pname = "diffbandit";
        inherit (source) version src;
        nativeBuildInputs = lib.optionals isLinux [ pkgs.autoPatchelfHook ];
        buildInputs = lib.optionals isLinux [ (lib.getLib pkgs.stdenv.cc.cc) ];
        installPhase = ''
          install -Dm755 diffbandit $out/bin/diffbandit
        '';
        meta = {
          license = lib.licenses.asl20;
          mainProgram = "diffbandit";
        };
      };

      terminalWidth = "\${COLUMNS:-$(tput cols)}";
      renderDiff = "${lib.getExe diffbandit} pager --dark --cells --width=${terminalWidth}";
      pager = "${renderDiff} | less -FRX";
    in
    {
      home.packages = [ diffbandit ];

      programs = {
        git.settings.core = { inherit pager; };

        jujutsu.settings.ui = {
          pager = [
            "sh"
            "-c"
            pager
          ];
          diff-formatter = ":git";
        };

        lazygit.settings.git.diffRenderers = [
          {
            type = "stdinFilter";
            name = "diffbandit";
            colorArg = "never";
            command = "diffbandit pager --{{colorScheme}} --width={{width}}";
          }
        ];
      };
    };
}
