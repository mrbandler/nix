{
  den.aspects.apps.provides.firefox.homeManager =
    { config, ... }:
    {
      stylix.targets.firefox.profileNames = [ config.home.username ];

      programs.firefox.enable = true;
    };
}
