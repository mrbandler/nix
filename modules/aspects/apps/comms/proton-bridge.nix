# local IMAP and SMTP server that gives mail clients access to Proton Mail
{
  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      {
        # nixpkgs builds the GUI for Linux only
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.protonmail-bridge-gui ];
      };

    provides.to-hosts.darwin.homebrew.casks = [ "proton-mail-bridge" ];
  };
}
