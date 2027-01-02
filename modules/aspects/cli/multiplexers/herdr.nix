{
  den.aspects.cli.provides.to-hosts.darwin.homebrew.casks = [ "herdr-app" ];

  den.aspects.cli.homeManager =
    { lib, pkgs, ... }:
    let
      herdr = lib.getExe pkgs.herdr;

      hook = pkgs.runCommand "herdr-claude-hook" { } ''
        export HOME=$TMPDIR
        mkdir -p $HOME/.claude
        ${herdr} integration install claude
        cp $HOME/.claude/hooks/herdr-agent-state.sh $out
        substituteInPlace $out --replace-fail 'python3' '${lib.getExe pkgs.python3}'
      '';

      skill = pkgs.runCommand "herdr-skill" { } ''
        mkdir -p $out
        ${herdr} --skill > $out/SKILL.md
      '';
    in
    {
      programs.herdr.enable = true;
      home.packages = [ pkgs.herdr-core ];

      programs.claude-code.skills.herdr = skill;

      home.file.".claude/hooks/herdr-agent-state.sh".source = hook;

      programs.claude-code.settings.hooks.SessionStart = [
        {
          matcher = "^(startup|resume|clear|compact|fork)$";
          hooks = [
            {
              type = "command";
              command = "bash ${hook} session";
              timeout = 10;
            }
          ];
        }
      ];
    };
}
