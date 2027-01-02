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

        ld = "lazydocker";
        dk = "docker compose";
        dku = "docker compose up -d";
        dkd = "docker compose down";
        kk = "k9s";
      };

    in
    {
      programs.nushell.shellAliases = shortcuts // replacements;

      home.shellAliases = shortcuts // replacements;
    };
}
