{
  den.aspects.development.homeManager =
    { pkgs, ... }:
    {
      programs.neovim = {
        enable = true;
        defaultEditor = false;
        vimAlias = true;
        viAlias = true;
        withRuby = false;
        withPython3 = false;

        extraPackages = with pkgs; [
          gcc
          gnumake
          statix
          tree-sitter
        ];
      };

      stylix.targets.neovim.enable = false;
      xdg.configFile."nvim".source = ./_neovim;
    };
}
