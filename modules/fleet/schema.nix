{ den, ... }:
{
  den.schema.host.includes = [
    den.aspects.core
    den.batteries.mutual-provider
  ];

  den.migrations.user-host-content.acknowledged = true;
}
