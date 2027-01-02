{
  den.aspects.cli.homeManager =
    { config, lib, ... }:
    let
      beforeHomeManagerSetup = lib.mkOrder 100;
      keepShellPlainInsideClaudeCode = ''
        [[ -n ''${CLAUDECODE:-} ]] && return
      '';
    in
    {
      programs.zsh = {
        enable = true;

        initContent = beforeHomeManagerSetup keepShellPlainInsideClaudeCode;

        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        history = {
          size = 100000;
          save = 100000;
          path = "${config.xdg.stateHome}/zsh/history";
          ignoreDups = true;
          ignoreSpace = true;
          share = true;
        };
      };
    };
}
