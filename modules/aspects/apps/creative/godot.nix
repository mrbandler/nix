{
  den.aspects.creative = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        catppuccin = pkgs.fetchFromGitHub {
          owner = "catppuccin";
          repo = "godot";
          rev = "d8b72b679078f0103a5e5c1ef793c1d698a563b1";
          hash = "sha256-Og69rMEsygVYpWVGvJGsCydQzRC9BXBQxyrJ4kfdUEo=";
        };
        theme = "${catppuccin}/themes/Catppuccin Mocha.tet";

        settingsDir =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "${config.home.homeDirectory}/Library/Application Support/Godot"
          else
            "${config.xdg.configHome}/godot";

        settings = {
          "text_editor/theme/color_theme" = ''"Catppuccin Mocha"'';
          "interface/theme/color_preset" = ''"Custom"'';
          "interface/theme/base_color" = "Color(0.118, 0.118, 0.18, 1)";
          "interface/theme/accent_color" = "Color(0.796, 0.651, 0.969, 1)";
          "interface/theme/contrast" = "0.2";
          "interface/theme/icon_saturation" = "0.6";
        }
        // lib.optionalAttrs config.programs.zed-editor.enable {
          "text_editor/external/use_external_editor" = "true";
          "text_editor/external/exec_path" = ''"${lib.getExe config.programs.zed-editor.package}"'';
          "text_editor/external/exec_flags" = ''"{project} {file}:{line}:{col}"'';
        };
      in
      {
        home.packages = [
          pkgs.gdtoolkit_4
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.godot_4 ];

        programs.helix.languages = {
          language-server.godot = {
            command = lib.getExe pkgs.netcat;
            args = [
              "127.0.0.1"
              "6005"
            ];
          };
          language = [
            {
              name = "gdscript";
              language-servers = [ "godot" ];
            }
          ];
        };

        xdg.configFile."godot/text_editor_themes/Catppuccin Mocha.tet" =
          lib.mkIf pkgs.stdenv.hostPlatform.isLinux
            { source = theme; };
        home.file."Library/Application Support/Godot/text_editor_themes/Catppuccin Mocha.tet" =
          lib.mkIf pkgs.stdenv.hostPlatform.isDarwin
            { source = theme; };

        home.activation.godotTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          for f in ${lib.escapeShellArg settingsDir}/editor_settings-4.*.tres; do
            [ -e "$f" ] || continue
            ${lib.concatLines (
              lib.mapAttrsToList (key: value: ''
                if grep -q ${lib.escapeShellArg "^${key} = "} "$f"; then
                  run sed -i ${lib.escapeShellArg "s|^${key} = .*|${key} = ${value}|"} "$f"
                else
                  run sed -i ${lib.escapeShellArg "$a ${key} = ${value}"} "$f"
                fi
              '') settings
            )}
          done
        '';
      };

    provides.to-hosts.darwin.homebrew.casks = [ "godot" ];
  };
}
