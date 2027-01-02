{
  den.aspects.development = {
    homeManager =
      { lib, pkgs, ... }:
      {
        programs.vscode = {
          enable = true;
          package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        };
      };

    provides.to-hosts.darwin.homebrew.casks = [ "visual-studio-code" ];
  };
}
