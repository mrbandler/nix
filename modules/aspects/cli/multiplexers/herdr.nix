# Agent multiplexer, to replace tuios. herdr's Claude integration writes into the
# Nix-managed ~/.claude, so its hook script and skill are built here instead.
{
  # the desktop app; it updates itself
  den.aspects.cli.provides.to-hosts.darwin.homebrew.casks = [ "herdr-app" ];

  den.aspects.cli.homeManager =
    { lib, pkgs, ... }:
    let
      herdr = lib.getExe pkgs.herdr;

      # the script `herdr integration install claude` writes; follows the pinned herdr
      hook = pkgs.runCommand "herdr-claude-hook" { } ''
        export HOME=$TMPDIR
        mkdir -p $HOME/.claude
        ${herdr} integration install claude
        cp $HOME/.claude/hooks/herdr-agent-state.sh $out
        # macOS has no python3 on PATH without the Xcode tools
        substituteInPlace $out --replace-fail 'python3' '${lib.getExe pkgs.python3}'
      '';

      # the release-matched skill bundled with the binary
      skill = pkgs.runCommand "herdr-skill" { } ''
        mkdir -p $out
        ${herdr} --skill > $out/SKILL.md
      '';
    in
    {
      programs.herdr.enable = true;
      # the app's terminal backend; the app finds it in ~/.nix-profile/bin
      home.packages = [ pkgs.herdr-core ];

      programs.claude-code.skills.herdr = skill;

      # where the installer puts the script; `herdr integration status` looks
      # for it here to see that the integration is installed
      home.file.".claude/hooks/herdr-agent-state.sh".source = hook;

      # reports the session to herdr so it can resume it after a server restart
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
