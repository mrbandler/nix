{
  den.hosts.aarch64-darwin.hermes.users.mrbandler = { };

  den.aspects.hermes = {
    darwin = {
      networking = {
        hostName = "hermes";
        computerName = "Hermes";
        localHostName = "hermes";
      };

      security.pam.services.sudo_local = {
        touchIdAuth = true;
        reattach = true;
      };

      # keep the MacBook awake on AC power so background agents keep running;
      # the display can still sleep, and battery settings stay as they are
      system.activationScripts.power.text = ''
        pmset -c sleep 0 displaysleep 30
      '';
    };

    provides.to-users =
      { user, ... }:
      {
        homeManager = {
          programs.zen-browser.profiles.${user.name}.settings."identity.fxaccounts.account.device.name" =
            "hermes";
        };
      };
  };
}
