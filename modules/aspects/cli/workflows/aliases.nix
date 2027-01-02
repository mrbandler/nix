{
  den.aspects.cli.homeManager =
    let
      replacements = {
        cat = "bat";
        df = "duf";
        du = "dust";
        top = "btop";
        watch = "viddy";
      };

      shortcuts = {
        lg = "lazygit";
        gs = "git status";
        gd = "git diff";
        gl = "git log --oneline";
        gp = "git pull";
        gcm = "git commit -m";
        ga = "git add";

        zed = "zeditor";

        ff = "fastfetch";

        dk = "docker compose";
        dku = "docker compose up -d";
        dkd = "docker compose down";
      };

    in
    {
      programs.nushell.shellAliases = shortcuts // replacements;

      home.shellAliases = shortcuts // replacements;
    };
}
