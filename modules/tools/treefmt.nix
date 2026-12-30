{ inputs, ... }:
{
  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem.treefmt = {
    programs = {
      nixfmt.enable = true;
      statix.enable = true;
      deadnix.enable = true;
      actionlint.enable = true;
    };
    # generated files, kept verbatim
    settings.global.excludes = [
      "**/_hardware-configuration.nix"
      "modules/_sources/*"
    ];
  };
}
