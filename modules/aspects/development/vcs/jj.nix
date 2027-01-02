{
  den.aspects.development.provides.vcs.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      vcs = import ./_identity.nix {
        inherit pkgs;
        devDir = config.development.devDir;
      };
      leaveLocalCommitsUnsigned = "drop";
    in
    {
      imports = [ ../core/_devdir.nix ];

      programs.jujutsu = {
        enable = true;
        settings = {
          user = vcs.default;

          signing = {
            backend = "ssh";
            inherit (vcs.signing) key;
            backends.ssh.program = vcs.signing.program;
            behavior = leaveLocalCommitsUnsigned;
          };

          git.sign-on-push = true;

          "--scope" = lib.mapAttrsToList (path: user: {
            "--when".repositories = [ path ];
            inherit user;
          }) vcs.contexts;
        };
      };
    };
}
