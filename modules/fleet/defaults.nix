{ lib, inputs, ... }:
let
  nixpkgsDefaults = {
    config.allowUnfree = true;
    overlays = [ inputs.nur.overlays.default ];
  };
  homeManagerBackup = {
    backupFileExtension = "bak";
    overwriteBackup = true;
  };
in
{
  den = {
    default = {
      darwin = {
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        system.stateVersion = 6;
        nixpkgs = nixpkgsDefaults;
        home-manager = homeManagerBackup;
      };

      nixos = {
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        system.stateVersion = lib.mkDefault "26.05";
        nixpkgs = nixpkgsDefaults;
        home-manager = homeManagerBackup;
      };

      homeManager = {
        home.stateVersion = lib.mkDefault "26.05";
        nixpkgs = nixpkgsDefaults;
        xdg.enable = true;
      };
    };

    schema.user.classes = lib.mkDefault [ "homeManager" ];
  };
}
