{
  den.aspects.development.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        nil
        bash-language-server
        taplo
        yaml-language-server
        vscode-langservers-extracted
        marksman
        lemminx
        dockerfile-language-server
        docker-compose-language-service

        nixfmt
        prettierd
      ];
    };
}
