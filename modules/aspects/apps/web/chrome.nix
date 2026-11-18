{
  # Chrome is the browser that chrome-devtools-mcp and Claude in Chrome support
  den.aspects.apps = {
    homeManager =
      { lib, pkgs, ... }:
      {
        # vendor-signed app: the cask keeps Gatekeeper happy on macOS
        home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.google-chrome;
      };

    # /Applications is where chrome-devtools-mcp looks for Chrome
    provides.to-hosts.darwin.homebrew.casks = [
      {
        name = "google-chrome";
        args.appdir = "/Applications";
      }
    ];
  };
}
