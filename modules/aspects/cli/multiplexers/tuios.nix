{
  den.aspects.cli.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
      tuios = lib.getExe pkgs.tuios;

      nixConfig = toml.generate "tuios-config.toml" {
        appearance = {
          theme = "catppuccin_mocha";
          preferred_shell = lib.getExe config.programs.nushell.package;
          hide_window_buttons = true;
          shared_borders = false;
          dock_workspace_tabs = true;
          whichkey_position = "bottom-right";
          focus_follows_mouse = false;
          new_window_follow_ssh = true;
          sidebar = {
            sections = "sessions,terminals,agents,git,files";
            show_numbers = true;
          };
        };

        dock = {
          left = [
            "mode"
            "workspaces"
            "trail"
          ];
          center = [ "windows" ];
          right = [
            "notifications"
            "copy-help"
          ];
        };

        spotlight.enabled = false;

        notifications.agent = {
          notify = false;
          sound_mode = "audio";
        };

        startup = {
          open_default_window = true;
          tiled = true;
          start_in_terminal_mode = true;
          layout = "master-stack";
        };

        screensaver = {
          enabled = true;
          effect = "matrix";
        };
      };

      configStub = pkgs.writeText "tuios-config-stub.toml" ''

        [startup]
        daemon = true
      '';

      stateReportTimeout = 5;
      permissionPromptTimeout = 310;
      claudeHook = timeout: {
        hooks = [
          {
            type = "command";
            command = "${tuios} agent-hook claude-code --integration 3";
            inherit timeout;
          }
        ];
      };
      claudeEvents = [
        "SessionStart"
        "UserPromptSubmit"
        "PreToolUse"
        "PostToolUse"
        "PostToolUseFailure"
        "PermissionDenied"
        "ElicitationResult"
        "Notification"
        "Stop"
        "StopFailure"
        "SessionEnd"
        "SubagentStart"
        "SubagentStop"
      ];

      piExtension = pkgs.runCommand "tuios-pi-extension" { } ''
        export HOME=$TMPDIR
        mkdir -p $HOME/.pi/agent
        ${tuios} integration install pi --command ${tuios}
        cp $HOME/.pi/agent/extensions/tuios-agent-state.ts $out
      '';
    in
    {
      home.packages = [ pkgs.tuios ];

      home.activation.copyTuiosNixConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run install -Dm444 ${nixConfig} ${lib.escapeShellArg "${config.xdg.configHome}/tuios/config.d/nix.toml"}
      '';

      home.activation.createTuiosConfigWhenMissing = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -e ${lib.escapeShellArg "${config.xdg.configHome}/tuios/config.toml"} ]; then
          run install -Dm600 ${configStub} ${lib.escapeShellArg "${config.xdg.configHome}/tuios/config.toml"}
        fi
      '';

      programs.claude-code.settings.hooks =
        lib.genAttrs claudeEvents (_: [ (claudeHook stateReportTimeout) ])
        // {
          PermissionRequest = [ (claudeHook permissionPromptTimeout) ];
        };

      home.file.".pi/agent/extensions/tuios-agent-state.ts" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        source = piExtension;
      };
    };
}
