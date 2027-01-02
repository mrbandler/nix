{
  den.aspects.cli.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      variablesWithPosixSyntax = [ "TERMINFO_DIRS" ];

      profileBins = [
        "${config.home.profileDirectory}/bin"
        "/run/current-system/sw/bin"
        "/nix/var/nix/profiles/default/bin"
      ]
      ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin "/opt/homebrew/bin";
    in
    {
      programs.nushell = {
        enable = true;

        settings = {
          show_banner = false;
          history = {
            file_format = "sqlite";
            max_size = 100000;
          };
          completions = {
            case_sensitive = false;
            partial = true;
            quick = true;
            algorithm = "fuzzy";
          };
          shell_integration = {
            osc2 = true;
            osc7 = true;
            osc133 = true;
            osc633 = true;
          };
        };

        environmentVariables = builtins.removeAttrs config.home.sessionVariables variablesWithPosixSyntax;

        extraEnv = lib.mkMerge [
          (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin ''
            $env.PATH = ($env.PATH | prepend [ ${
              lib.concatMapStringsSep " " (p: "\"${p}\"") profileBins
            } ] | uniq)
          '')
          ''
            $env.PATH = ($env.PATH | prepend [ ${
              lib.concatMapStringsSep " " (
                p: "$\"${lib.replaceStrings [ "$HOME" ] [ "($env.HOME)" ] p}\""
              ) config.home.sessionPath
            } ] | uniq)
          ''
        ];
      };
    };
}
