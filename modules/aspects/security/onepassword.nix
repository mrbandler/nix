{ inputs, ... }:
{
  flake-file.inputs = {
    opnix = {
      url = "github:brizzbuzz/opnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  den.aspects.security = {
    provides.to-hosts =
      { user, ... }:
      {
        darwin.homebrew.casks = [
          {
            name = "1password";
            args.appdir = "/Applications";
          }
        ];

        nixos.programs = {
          _1password.enable = true;
          _1password-gui = {
            enable = true;
            polkitPolicyOwners = [ user.userName ];
          };
        };
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        agentSock =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\""
          else
            "~/.1password/agent.sock";
      in
      {
        imports = [
          inputs.opnix.homeManagerModules.default
        ];

        lib.opnix.mkSecret = name: reference: {
          inherit reference;
          path = ".local/share/opnix/secrets/${name}";
          group = if pkgs.stdenv.hostPlatform.isDarwin then "staff" else "users";
        };

        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs._1password-cli ];

        programs = {
          ssh = {
            enable = true;
            enableDefaultConfig = false;
            settings."*" = {
              IdentityAgent = agentSock;
              IPQoS = "none";
            };
          };

          onepassword-secrets = {
            enable = true;
            tokenFile = "${config.home.homeDirectory}/.config/opnix/token";
            secrets.githubToken = config.lib.opnix.mkSecret "github-token" "op://Nix/gh/token";
          };
        };

        home.file.".config/1Password/ssh/agent.toml".text = ''
          [[ssh-keys]]
          vault = "Development"
        '';

        home.file.".config/opnix/.keep".text = "";

        systemd.user.services.onepassword = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          Unit = {
            Description = "1Password, started silently";
            PartOf = [ "graphical-session.target" ];
            After = [ "graphical-session.target" ];
          };
          Service.ExecStart = "/run/current-system/sw/bin/1password --silent";
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
  };
}
