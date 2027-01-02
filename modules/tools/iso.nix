{ inputs, lib, ... }:
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      identity = import ../aspects/development/vcs/_identity.nix {
        devDir = "";
        inherit pkgs;
      };
      iso = inputs.nixpkgs.lib.nixosSystem {
        modules = [
          "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          {
            nixpkgs.hostPlatform = system;
            nix.settings.experimental-features = [
              "nix-command"
              "flakes"
            ];
            environment.systemPackages = [ config.packages.install ];
            users.users.root.openssh.authorizedKeys.keys = [ identity.signing.key ];
          }
        ];
      };
    in
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        iso = iso.config.system.build.isoImage;
      };
    };
}
