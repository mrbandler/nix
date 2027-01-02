{
  den.aspects.cli.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          jq
          just
          duf
          dust
          ncdu
          ouch
          tokei
          gitnr
          viddy
          yq-go
          doggo
          devenv
          ffmpeg-full
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [
          trashy
          kmon
          proton-vpn-cli
        ];
    };
}
