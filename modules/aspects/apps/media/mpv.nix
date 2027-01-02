{
  den.aspects.apps.homeManager =
    { lib, pkgs, ... }:
    {
      programs.mpv = {
        enable = true;
        config = {
          vo = "gpu-next";
          hwdec = "auto-safe";
          gpu-api = lib.mkIf pkgs.stdenv.hostPlatform.isLinux "vulkan";

          volume = 80;
          volume-max = 150;

          sub-auto = "fuzzy";
          sub-font-size = 40;

          osd-bar = false;
          osd-font-size = 30;

          save-position-on-quit = true;
          keep-open = true;
        };
      };
    };
}
