{
  den.aspects.desktop.provides.hammerspoon = {
    provides.to-hosts.darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager =
      { lib, pkgs, ... }:
      {
        home.file.".hammerspoon/init.lua" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          text = ''
            hs.autoLaunch(true)
            hs.dockIcon(false)

            local keys = hs.keycodes.map
            local events = hs.eventtap.event
            local fnLayer = {
              [keys.i] = keys.up,
              [keys.j] = keys.left,
              [keys.k] = keys.down,
              [keys.l] = keys.right,
              [keys.u] = keys.home,
              [keys.o] = keys["end"],
              [keys.p] = keys.forwarddelete,
            }

            fnLayerTap = hs.eventtap.new({ events.types.keyDown, events.types.keyUp }, function(event)
              local target = fnLayer[event:getKeyCode()]
              local flags = event:getFlags()
              if not target or not flags.fn then
                return false
              end
              local isDown = event:getType() == events.types.keyDown
              return true, { events.newKeyEvent(target, isDown):setFlags(flags) }
            end):start()
          '';
        };
      };
  };
}
