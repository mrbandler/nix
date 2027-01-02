{
  den.aspects.desktop.provides.omniwm.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kb = config.desktop.keybindings;
      nav = kb.navigation;
      mon = kb.monitor;
      lay = kb.layout;
      app = kb.applications;
      inherit (config.lib.stylix) colors;
      toLua = lib.generators.toLua { };

      keys = {
        BracketLeft = "Left Bracket";
        BracketRight = "Right Bracket";
      };
      chord =
        bindStr:
        let
          parts = lib.splitString "+" bindStr;
          key = lib.last parts;
        in
        lib.concatStringsSep "+" (map (m: kb.modifiers.${m}) (lib.init parts) ++ [ (keys.${key} or key) ]);

      bind = bindStr: action: "omniwm.keymap.set(${toLua (chord bindStr)}, ${action})";
      cmd = bindStr: action: bind bindStr "omniwm.cmd.${action}";
      launch = bindStr: argv: bind bindStr "omniwm.act.launch(${toLua argv})";

      ghostty = [
        "/usr/bin/open"
        "-na"
        "${config.programs.ghostty.package}/Applications/Ghostty.app"
      ];
      zen = "${config.home.profileDirectory}/bin/zen-beta";

      binds = [
        (launch kb.launcher [
          "${config.home.profileDirectory}/bin/vicinae"
          "toggle"
        ])
        (launch app.terminal ghostty)
        (launch app.fileManager [
          "/usr/bin/open"
          config.home.homeDirectory
        ])
        (launch app.browser [ zen ])
        (launch app.privateBrowser [
          zen
          "--private-window"
        ])

        (cmd nav.focusColumnLeft ''focus("left")'')
        (cmd nav.focusColumnRight ''focus("right")'')
        (cmd nav.focusWindowUp ''focus("up")'')
        (cmd nav.focusWindowDown ''focus("down")'')
        (cmd nav.moveColumnLeft ''moveColumn("left")'')
        (cmd nav.moveColumnRight ''moveColumn("right")'')
        (cmd nav.moveWindowUp "moveWindowUp()")
        (cmd nav.moveWindowDown "moveWindowDown()")
        (cmd nav.focusWorkspaceUp ''switchWorkspace("prev")'')
        (cmd nav.moveToWorkspaceUp ''moveColumnToWorkspace("up")'')
        (cmd nav.moveToWorkspaceDown ''moveColumnToWorkspace("down")'')
        (cmd nav.focusFirstColumn ''focusColumn("first")'')
        (cmd nav.focusLastColumn ''focusColumn("last")'')
        (cmd nav.moveColumnFirst "moveColumnToFirst()")
        (cmd nav.moveColumnLast "moveColumnToLast()")
        (cmd nav.consumeFromLeft "consumeOrExpelWindowLeft()")
        (cmd nav.consumeFromRight "consumeOrExpelWindowRight()")
        (cmd nav.expelToLeft "consumeOrExpelWindowLeft()")
        (cmd nav.expelToRight "consumeOrExpelWindowRight()")

        (cmd mon.focusMonitorLeft ''focusMonitor("prev")'')
        (cmd mon.focusMonitorRight ''focusMonitor("next")'')
        (cmd mon.focusMonitorUp ''focusMonitor("prev")'')
        (cmd mon.focusMonitorDown ''focusMonitor("next")'')
        (cmd mon.moveToMonitorLeft ''moveToMonitor("left")'')
        (cmd mon.moveToMonitorRight ''moveToMonitor("right")'')
        (cmd mon.moveToMonitorUp ''moveToMonitor("up")'')
        (cmd mon.moveToMonitorDown ''moveToMonitor("down")'')

        (cmd lay.resizeWidthDecrease ''setContainerPrimarySpan("-10%")'')
        (cmd lay.resizeWidthIncrease ''setContainerPrimarySpan("+10%")'')
        (cmd lay.resizeHeightDecrease ''setWindowSecondarySpan("-10%")'')
        (cmd lay.resizeHeightIncrease ''setWindowSecondarySpan("+10%")'')
        (cmd lay.cyclePresetWidth ''cycleSize("forward")'')
        (cmd lay.cyclePresetHeight ''cycleWindowSecondarySpan("forward")'')
        (cmd lay.maximize "toggleContainerFullPrimarySpan()")
        (cmd lay.fullscreen "toggleNativeFullscreen()")
        (cmd lay.expand "expandContainerToAvailablePrimarySpan()")
        (cmd lay.center ''alignColumn("center")'')
        (cmd lay.switchFloatingFocus "toggleFloatingFocus()")
        (cmd lay.toggleTabbed "toggleColumnTabbed()")
        (cmd kb.window.overview "toggleOverview()")
        (cmd kb.window.menu "openMenuAnywhere()")
      ]
      ++ map (bindStr: cmd bindStr "closeFocusedWindow()") kb.window.close
      ++ lib.concatMap (n: [
        (cmd "${nav.focusWorkspacePrefix}+${toString n}" "switchWorkspace(${toString n})")
        (cmd "${nav.moveToWorkspacePrefix}+${toString n}" "moveColumnToWorkspace(${toString n})")
      ]) (lib.range 1 9);

      papirus = pkgs.fetchFromGitHub {
        owner = "PapirusDevelopmentTeam";
        repo = "papirus-icon-theme";
        tag = "20260801";
        sparseCheckout = [ "Papirus/64x64/apps" ];
        hash = "sha256-KH3zq81v6/yAyL9YMqLAl8DMeYkP2QgwiRToiWyRV/k=";
      };

      settings = {
        general = {
          updateChecksEnabled = false;
          workspaceSwitchWrapAround = false;
          systemHyperTrigger = "Caps Lock";
          hyperKeyModifiers = "Control+Option";
        };
        hotkeys =
          map
            (id: {
              inherit id;
              binding = "Unassigned";
            })
            [
              "undo"
              "redo"
            ];
        gaps = {
          size = 14;
          fullscreenUsesOuterGaps = true;
        };
        niri.containerPrimarySpanPresets = [
          0.33333
          0.5
          0.66667
          1.0
        ];
        borders = {
          width = 2;
          color = {
            red = lib.toInt colors.base0E-rgb-r / 255.0;
            green = lib.toInt colors.base0E-rgb-g / 255.0;
            blue = lib.toInt colors.base0E-rgb-b / 255.0;
            alpha = 1;
          };
        };
        workspaceBar = {
          enabled = true;
          hideEmptyWorkspaces = true;
          iconOverrides = lib.mapAttrs (_: icon: "${papirus}/Papirus/64x64/apps/${icon}.svg") {
            "app.zen-browser.zen" = "zen-browser";
            "blockbench" = "blockbench";
            "com.1password.1password" = "1password";
            "com.apple.finder" = "system-file-manager";
            "com.blackmagic-design.DaVinciResolveLite" = "davinci-resolve";
            "com.google.Chrome" = "google-chrome";
            "com.google.drivefs" = "google-drive";
            "com.hnc.Discord" = "discord";
            "com.microsoft.VSCode" = "visual-studio-code";
            "com.mitchellh.ghostty" = "com.mitchellh.ghostty";
            "com.obsproject.obs-studio" = "com.obsproject.Studio";
            "com.protonmail.bridge" = "proton-mail";
            "com.spotify.client" = "spotify";
            "com.tdesktop.Telegram" = "telegram";
            "com.valvesoftware.steam" = "steam";
            "dev.zed.Zed" = "zed";
            "io.itch.mac" = "itch";
            "io.mpv" = "mpv";
            "md.obsidian" = "obsidian";
            "net.whatsapp.WhatsApp" = "whatsapp";
            "org.blenderfoundation.blender" = "blender";
            "org.freecad.FreeCAD" = "freecad";
            "org.godotengine.godot" = "godot";
            "org.inkscape.Inkscape" = "inkscape";
            "org.krita" = "krita";
            "org.tenacityaudio.tenacity" = "tenacity";
          };
        };
        workspaces =
          lib.imap1
            (n: id: {
              inherit id;
              name = toString n;
              layoutType = "niri";
              monitorAssignment.type = if n == 6 || n == 7 then "secondary" else "main";
            })
            [
              "AD36F001-C57E-41A5-AC1D-DF5249D007F0"
              "454CECD4-5E9D-4ED1-95D7-979D48817F5F"
              "BEB842B5-E894-4791-9FD1-397C3CDD3538"
              "248AA883-2261-4D45-943C-79C0E46A232B"
              "8B8C45D6-CE9E-41D9-BD50-BE4989D5E3DE"
              "5953F2BF-A378-4266-91B2-287174C4FA4D"
              "A7D5E104-6985-4516-8ED5-07F144F2A33D"
              "0E18F6B0-345A-4078-8B21-33641F07A861"
              "8D4D711C-2B2F-4FEC-86BF-FA952037738A"
            ];
        statusBar.enabled = false;
      };

      shell.profiles.default = {
        theme = "stylix";
        leading = [
          "apple-menu"
          "workspaces"
        ];
        center = [
          "active-window"
          "privacy"
        ];
        trailing = [
          "omni-monitor"
          "divider@1"
          "tailscale"
          "wifi"
          "bluetooth"
          "divider@2"
          "input-source"
          "battery-details"
          "divider@3"
          "control-center"
          "notifications"
          "clock"
        ];
        widgets = {
          workspaces = {
            indicator = "dots";
            compact = true;
          };
          omni-monitor = {
            look = "orbit";
            number = false;
          };
          battery-details.percent = "off";
        }
        // lib.genAttrs [ "divider@1" "divider@2" "divider@3" ] (_: {
          style = "dot";
          width = 4;
          color = "border";
        });
        workspaceBar = {
          windowLevel = "floating";
          fullWidthNotchMode = "splitAroundNotch";
          barFill = "background";
          showAccentHighlights = false;
          showItemBackgrounds = false;
        };
      };

      theme.dark = lib.mapAttrs (_: color: "#${color}") {
        background = colors.base00;
        surface = colors.base01;
        elevatedSurface = colors.base02;
        foreground = colors.base05;
        secondaryForeground = colors.base05;
        mutedForeground = colors.base04;
        border = colors.base03;
        accent = colors.base0E;
        accentForeground = colors.base00;
        success = colors.base0B;
        warning = colors.base0A;
        error = colors.base08;
        focus = colors.base0E;
        badge = colors.base08;
        red = colors.base08;
        orange = colors.base09;
        yellow = colors.base0A;
        green = colors.base0B;
        teal = colors.base0C;
        blue = colors.base0D;
        purple = colors.base0E;
      };

      communityWidgets = pkgs.fetchFromGitHub {
        owner = "r00tnix";
        repo = "omniwm-widgets";
        rev = "8b18da0f0471341cd349c13237aff2599ef947de";
        hash = "sha256-hRPtOqG8UJheW25xEehmHQvlGJW7UrK+NB8CuGHaRck=";
      };
      omnishellWidgets = pkgs.fetchFromGitHub {
        owner = "OmniNull";
        repo = "omnishell-widgets";
        rev = "7b8086968b37dcda80b4a8b8ed75734ebba70b17";
        hash = "sha256-mWE4GxXVpbCKcR/W9GK9w0U3f/NOChh3vLFTi3sHMKA=";
      };
      widget = source: {
        inherit source;
        recursive = true;
      };

      clockLuau = ''
        local look = require("../lib/look")
        local calendar = require("../lib/calendar")

        interval = 1

        function render(ctx: Context)
          local scale = look.scale(ctx)
          return look.bar(ctx, {
            gap = 8 * scale,
            onClick = ui.popout,
            look.text({ text = ctx.data.date, size = 13 * scale, color = "secondaryForeground" }),
            look.text({
              text = ctx.format.date(ctx.data.seconds, "jmmss") or ctx.data.clock,
              size = 13 * scale,
              weight = "medium",
              reserve = "00:00:00 PM",
            }),
          })
        end

        function popout(ctx: Context)
          return calendar.popout(ctx)
        end
      '';

      activeWindowLuau = ''
        local look = require("../lib/look")

        local function label(bundle: string, app: string, title: string): string
          if bundle == "com.mitchellh.ghostty" then
            local folder = string.match(title, "^(.-)> ") or title
            for _, prefix in { "~", "/", "…" } do
              if string.sub(folder, 1, #prefix) == prefix then
                return folder
              end
            end
          end
          return app
        end

        function render(ctx: Context)
          local data = ctx.data
          if data.app == "" then
            return ui.box({ w = 0, h = 0 })
          end
          local scale = look.scale(ctx)
          return look.bar(ctx, {
            onClick = "open-command-palette windows",
            help = if data.title ~= "" then data.app .. ": " .. data.title else data.app,
            ui.icon({ app = data.bundle, w = 18 * scale, h = 18 * scale, placeholder = "app.dashed" }),
            look.text({
              text = label(data.bundle, data.app, data.title),
              size = 13 * scale,
              weight = "medium",
              maxWidth = 400,
            }),
          })
        end
      '';

      settingsLuau = ''
        --!strict
        local settings: OmniWMSettings = ${toLua settings}
        return settings
      '';

      initLuau = ''
        --!strict
        ${lib.concatStringsSep "\n" binds}

        require("./tailscale")

        omniwm.rule({ bundleId = "com.1password.1password", layout = "float" })

        local function occupied(workspace: ConfigWorkspaceRow): boolean
          local counts = workspace.windowCounts
          return counts ~= nil and counts.tiled + counts.floating > 0
        end

        omniwm.keymap.set(${toLua (chord nav.focusWorkspaceDown)}, function(ctx: ConfigContext)
          local current: ConfigWorkspaceRow? = nil
          local empty: ConfigWorkspaceRow? = nil
          for _, workspace in ctx.workspaces or {} do
            if workspace.name == ctx.workspace then
              current = workspace
            elseif current and workspace.monitor == current.monitor then
              if occupied(workspace) then
                omniwm.dispatch(omniwm.cmd.switchWorkspace("next"))
                return
              end
              empty = empty or workspace
            end
          end
          if current and empty and occupied(current) then
            omniwm.dispatch(omniwm.cmd.switchWorkspace(empty.name))
          end
        end, { label = "Next workspace", reads = { "workspaces", "details" } })

        local function center(window: ConfigWindowRow, monitors: { read [number]: ConfigMonitorRow }?)
          for _, monitor in monitors or {} do
            local area = monitor.visibleFrame
            if monitor.id == window.monitor and area then
              local frame: ConfigFloatingFrame = {
                x = area.x + area.width * 0.15,
                y = area.y + area.height * 0.2,
                width = area.width * 0.7,
                height = area.height * 0.6,
              }
              omniwm.dispatch("window", "set-floating-frame", window.id, frame)
            end
          end
        end

        omniwm.keymap.set(${toLua (chord lay.toggleFloating)}, function(ctx: ConfigContext)
          omniwm.dispatch(omniwm.cmd.toggleFocusedWindowFloating())
          for _, window in ctx.workspaceWindows or {} do
            if window.id == ctx.windowId and not window.floating then
              center(window, ctx.monitors)
              omniwm.dispatch("window", "focus", window.id)
            end
          end
        end, { label = "Toggle floating", reads = { "workspaceWindows", "monitors", "frames" } })

        local awaitingScratch = false

        omniwm.on("window.open", function(event: ConfigWindowEdge)
          for _, window in event.windows or {} do
            if awaitingScratch and window.id == event.id then
              awaitingScratch = false
              omniwm.dispatch("window", "assign-to-scratchpad", window.id, 1)
              center(window, event.monitors)
              omniwm.dispatch(omniwm.cmd.scratchpad("toggle", 1))
            end
          end
        end, { reads = { "windows", "monitors", "frames" }, filter = { bundleId = "com.mitchellh.ghostty" } })

        omniwm.keymap.set(${toLua (chord app.scratchTerminal)}, function(ctx: ConfigContext)
          for _, window in ctx.windows or {} do
            if window.scratchpadSlot == 1 then
              center(window, ctx.monitors)
              omniwm.dispatch(omniwm.cmd.scratchpad("toggle", 1))
              return
            end
          end
          awaitingScratch = true
          omniwm.launch(${
            toLua (
              ghostty
              ++ [
                "--args"
                "--title=scratch"
                "--command=${lib.getExe pkgs.tuios} attach scratch -c"
              ]
            )
          })
        end, { label = "Scratch terminal", reads = { "windows", "monitors", "frames", "details" } })
      '';

      definitions = "${config.programs.omniwm.package}/Applications/OmniWM.app/Contents/Resources/OmniWM_OmniWM.bundle/Contents/Resources/omniwm-config.d.luau";
      configFiles =
        pkgs.runCommand "omniwm-config"
          {
            nativeBuildInputs = [ pkgs.luau-lsp ];
            inherit settingsLuau initLuau;
            passAsFile = [
              "settingsLuau"
              "initLuau"
            ];
          }
          ''
            mkdir "$out"
            cp "$settingsLuauPath" "$out/settings.luau"
            substitute ${communityWidgets}/flex/tailscale/init.luau "$out/tailscale.luau" \
              --replace-fail /usr/local/bin/tailscale ${lib.getExe pkgs.tailscale}
            cp "$initLuauPath" "$out/main.luau"
            luau-lsp analyze --platform=standard --flag:LuauSolverV2=true \
              --definitions=@omniwm=${definitions} "$out/settings.luau" "$out/main.luau"
            mv "$out/main.luau" "$out/init.luau"
          '';
    in
    {
      imports = [ ../core/_keybindings.nix ];

      config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        programs.omniwm.enable = true;
        xdg.configFile = {
          "omniwm/settings.luau".source = "${configFiles}/settings.luau";
          "omniwm/init.luau".source = "${configFiles}/init.luau";
          "omniwm/tailscale.luau".source = "${configFiles}/tailscale.luau";
          "omniwm/shell/shell.luau".text = "return ${toLua shell}";
          "omniwm/shell/widgets/active-window/init.luau".text = activeWindowLuau;
          "omniwm/shell/widgets/clock/init.luau".text = clockLuau;
          "omniwm/shell/widgets/divider" = widget "${communityWidgets}/widgets/divider";
          "omniwm/shell/widgets/tailscale" = widget "${communityWidgets}/widgets/tailscale";
          "omniwm/shell/widgets/omni-monitor" = widget "${omnishellWidgets}/widgets/omni-monitor";
          "omniwm/shell/themes/stylix.luau".text = "return ${toLua theme}";
        };
      };
    };
}
