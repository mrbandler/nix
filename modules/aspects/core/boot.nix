{
  den.aspects.core.nixos = {
    boot = {
      loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot = {
          enable = true;
          editor = false;
          configurationLimit = 20;
        };
        timeout = 3;
      };
      consoleLogLevel = 4;
      tmp = {
        useTmpfs = true;
        cleanOnBoot = true;
      };
    };

    systemd.services.nix-daemon.environment.TMPDIR = "/var/tmp";

    zramSwap = {
      enable = true;
      memoryPercent = 50;
      priority = 5;
      algorithm = "zstd";
    };
  };
}
