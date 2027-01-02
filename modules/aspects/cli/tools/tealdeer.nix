let
  weekInHours = 7 * 24;
in
{
  den.aspects.cli.homeManager.programs.tealdeer = {
    enable = true;
    settings.updates = {
      auto_update = true;
      auto_update_interval_hours = weekInHours;
    };
  };
}
