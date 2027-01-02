{ config, lib, ... }:
{
  options.development.devDir = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/dev";
    description = "Base path of the development directories.";
  };
}
