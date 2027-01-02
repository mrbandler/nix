{
  den.aspects.cli.homeManager = _: {
    home.sessionVariables = {
      TERMINAL = "ghostty";
      EDITOR = "hx";
      VISUAL = "zeditor";
      PAGER = "bat --style=plain";
      BROWSER = "zen-beta";
    };

    home.sessionPath = [ "$HOME/.local/bin" ];
  };
}
