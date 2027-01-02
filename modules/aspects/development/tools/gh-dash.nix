{
  den.aspects.development.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.gh-enhance ];

      programs.gh-dash = {
        enable = true;
        settings.keybindings.prs = [
          {
            key = "d";
            name = "diffnav";
            command = "gh pr diff --repo {{.RepoName}} {{.PrNumber}} | diffnav";
          }
          {
            key = "a";
            name = "enhance";
            command = "gh-enhance";
          }
        ];
      };
    };
}
