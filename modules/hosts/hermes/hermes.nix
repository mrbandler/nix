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

      system.activationScripts.power.text = ''
        pmset -c sleep 35 displaysleep 30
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
