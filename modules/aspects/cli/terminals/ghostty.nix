{
  den.aspects.cli.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin;
    in
    {
      home.file.".hushlogin" = lib.mkIf isDarwin { text = ""; };

      programs.ghostty = {
        enable = true;
        package = lib.mkIf isDarwin pkgs.ghostty-bin;

        settings = {
          command = lib.getExe config.programs.nushell.package;

          window-padding-x = 6;
          window-padding-y = 6;
          window-padding-balance = true;
          scrollbar = "never";
          resize-overlay = "never";
          confirm-close-surface = false;

          adjust-cell-height = "-10%";
          cursor-style = "underline";
          cursor-style-blink = true;
          shell-integration-features = "no-cursor";

          keybind = [ "ctrl+enter=unbind" ];
        }
        // (
          if isDarwin then
            {
              macos-titlebar-style = "hidden";
              env = [ "XDG_CONFIG_HOME=${config.xdg.configHome}" ];
              auto-update = "off";
              quit-after-last-window-closed = true;
            }
          else
            {
              window-decoration = "none";
            }
        );
      };
    };
}
