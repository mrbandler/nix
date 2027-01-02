{
  den.aspects.creative = {
    homeManager =
      { lib, pkgs, ... }:
      {
        xdg.desktopEntries.material-maker = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          name = "Material Maker";
          genericName = "Material Editor";
          exec = "material-maker";
          icon = "${pkgs.material-maker}/share/material-maker/examples/mm_icon.png";
          categories = [
            "Graphics"
            "3DGraphics"
          ];
        };

        home.packages =
          with pkgs;
          [
            tenacity
            rapidraw
            darktable
          ]
          ++ lib.optionals stdenv.hostPlatform.isLinux [
            libresprite

            blender
            blockbench
            material-maker
            freecad

            krita
            graphite
            inkscape

            reaper

            unityhub
          ];
      };

    provides.to-hosts.darwin.homebrew.masApps."DaVinci Resolve" = 571213070;

    provides.to-hosts.darwin.homebrew.casks = [
      "blender"
      "blockbench"
      "material-maker"
      "freecad"
      "krita"
      "inkscape"
      "reaper"
      "unity-hub"
    ];
  };
}
