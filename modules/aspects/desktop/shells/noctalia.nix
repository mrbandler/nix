{
  den.aspects.desktop.provides.noctalia = {
    provides.to-hosts =
      { user, ... }:
      {
        nixos =
          { pkgs, ... }:
          {
            programs.noctalia = {
              enable = true;
              recommendedServices.enable = true;
            };

            services.displayManager.noctalia-greeter = {
              enable = true;
              passwordlessSyncUsers = [ user.userName ];
              cursorTheme = {
                package = pkgs.bibata-cursors;
                name = "Bibata-Modern-Classic";
              };
              settings = {
                session.default = "niri";
                user.default = user.userName;
                appearance = {
                  scheme = "Catppuccin";
                  theme_mode = "dark";
                };
                keyboard = {
                  layout = "us,de";
                  options = "grp:win_space_toggle";
                };
                cursor.size = 24;
              };
            };
          };
      };

    homeManager =
      { lib, pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        programs.noctalia = {
          enable = true;
          systemd.enable = true;
          settings = lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./_noctalia/settings.toml)) {
            shell.launch_apps_as_systemd_services = true;
            wallpaper.transition = [ "fade" ];
          };
        };
      };
  };
}
