{ lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
  bySystem = { darwin, linux }: if pkgs.stdenv.hostPlatform.isDarwin then darwin else linux;
  bind =
    default:
    mkOption {
      inherit default;
      type = types.str;
    };
in
{
  options.desktop.keybindings = {
    modifiers = {
      Mod = bind (bySystem {
        darwin = "Hyper";
        linux = "Super";
      });
      Mod2 = bind (bySystem {
        darwin = "Hyper+Command";
        linux = "Super+Alt";
      });
    };

    launcher = bind "Mod+Space";

    applications = {
      terminal = bind "Mod+Return";
      scratchTerminal = bind "Mod2+Return";
      fileManager = bind "Mod+E";
      browser = bind "Mod+B";
      privateBrowser = bind "Mod2+B";
      passwordManager = bind "Mod+S";
    };

    monitor = {
      focusMonitorLeft = bind "Mod+N";
      focusMonitorRight = bind "Mod+Period";
      focusMonitorDown = bind "Mod+M";
      focusMonitorUp = bind "Mod+Comma";
      moveToMonitorLeft = bind "Mod2+N";
      moveToMonitorRight = bind "Mod2+Period";
      moveToMonitorDown = bind "Mod2+M";
      moveToMonitorUp = bind "Mod2+Comma";
    };

    navigation = {
      focusColumnLeft = bind "Mod+H";
      focusColumnRight = bind "Mod+L";
      focusWindowUp = bind "Mod+K";
      focusWindowDown = bind "Mod+J";
      moveColumnLeft = bind "Mod2+H";
      moveColumnRight = bind "Mod2+L";
      moveWindowUp = bind "Mod2+K";
      moveWindowDown = bind "Mod2+J";
      focusWorkspaceUp = bind "Mod+I";
      focusWorkspaceDown = bind "Mod+U";
      moveToWorkspaceUp = bind "Mod2+I";
      moveToWorkspaceDown = bind "Mod2+U";
      focusFirstColumn = bind "Mod+Home";
      focusLastColumn = bind "Mod+End";
      moveColumnFirst = bind "Mod2+Home";
      moveColumnLast = bind "Mod2+End";
      consumeFromLeft = bind "Mod+BracketLeft";
      consumeFromRight = bind "Mod+BracketRight";
      expelToLeft = bind "Mod2+BracketLeft";
      expelToRight = bind "Mod2+BracketRight";
      focusWorkspacePrefix = bind "Mod";
      moveToWorkspacePrefix = bind "Mod2";
    };

    layout = {
      resizeWidthDecrease = bind "Mod+Minus";
      resizeWidthIncrease = bind "Mod+Equal";
      resizeHeightDecrease = bind "Mod2+Minus";
      resizeHeightIncrease = bind "Mod2+Equal";
      cyclePresetWidth = bind "Mod+R";
      cyclePresetHeight = bind "Mod2+R";
      maximize = bind "Mod+F";
      fullscreen = bind "Mod2+F";
      expand = bind "Mod+X";
      center = bind "Mod+C";
      toggleFloating = bind "Mod+V";
      switchFloatingFocus = bind "Mod2+V";
      toggleTabbed = bind "Mod+T";
    };

    window = {
      close = mkOption {
        default = [
          "Mod+Q"
          "Mod+Y"
        ];
        type = types.listOf types.str;
      };
      overview = bind "Mod+O";
      menu = bind "Mod+D";
      inhibitShortcuts = bind "Mod+Escape";
    };

    shell = {
      notifications = bind "Mod+G";
      lock = bind "Mod+A";
      session = bind "Mod+P";
    };
  };
}
