{
  den.aspects.development.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Godot serves LSP over TCP; this bridges it to stdio
      gdscriptBridge = pkgs.fetchFromGitHub {
        owner = "twaananen";
        repo = "claude-code-gdscript";
        rev = "58f421b8f4e1466a76bf21293900fe650888d31b";
        hash = "sha256-eCD0UkK+uqptKgygx4MkBL3inlp6V5NjHzNjZF7Oe6U=";
      };

      servers = {
        nixd = {
          cmd = [ "nixd" ];
          languages.nix = [ ".nix" ];
        };
        rust-analyzer = {
          cmd = [ "rust-analyzer" ];
          languages.rust = [ ".rs" ];
        };
        gopls = {
          cmd = [ "gopls" ];
          languages.go = [ ".go" ];
        };
        csharp-ls = {
          cmd = [ "csharp-ls" ];
          languages.csharp = [ ".cs" ];
        };
        clangd = {
          cmd = [
            "clangd"
            "--background-index"
          ];
          languages = {
            c = [
              ".c"
              ".h"
            ];
            cpp = [
              ".cpp"
              ".cc"
              ".cxx"
              ".hpp"
              ".hxx"
              ".C"
              ".H"
            ];
          };
        };
        typescript = {
          cmd = [
            "typescript-language-server"
            "--stdio"
          ];
          languages = {
            typescript = [
              ".ts"
              ".mts"
              ".cts"
            ];
            typescriptreact = [ ".tsx" ];
            javascript = [
              ".js"
              ".mjs"
              ".cjs"
            ];
            javascriptreact = [ ".jsx" ];
          };
        };
        pyright = {
          cmd = [
            "pyright-langserver"
            "--stdio"
          ];
          languages.python = [
            ".py"
            ".pyi"
          ];
        };
        taplo = {
          cmd = [
            "taplo"
            "lsp"
            "stdio"
          ];
          languages.toml = [ ".toml" ];
        };
        yaml-language-server = {
          cmd = [
            "yaml-language-server"
            "--stdio"
          ];
          languages.yaml = [
            ".yaml"
            ".yml"
          ];
        };
        marksman = {
          cmd = [
            "marksman"
            "server"
          ];
          languages.markdown = [ ".md" ];
        };
        tofu-ls = {
          cmd = [
            "tofu-ls"
            "serve"
          ];
          languages = {
            opentofu = [
              ".tf"
              ".tofu"
            ];
            opentofu-vars = [ ".tfvars" ];
          };
        };
        gdscript = {
          cmd = [
            (lib.getExe pkgs.nodejs)
            "${gdscriptBridge}/bridge/gdscript-lsp-bridge.mjs"
          ];
          languages.gdscript = [ ".gd" ];
          extra.startupTimeout = 30000;
        };
      };

      viaDirenv =
        _: s:
        {
          command = lib.getExe config.programs.direnv.package;
          args = [
            "exec"
            "\${CLAUDE_PROJECT_DIR}"
          ]
          ++ s.cmd;
          extensionToLanguage = lib.concatMapAttrs (
            language: extensions: lib.genAttrs extensions (_: language)
          ) s.languages;
        }
        // s.extra or { };

      plugin = pkgs.writeTextDir ".claude-plugin/plugin.json" (
        builtins.toJSON {
          name = "devenv-lsp";
          version = "0.1.0";
          description = "Language servers from the project's devenv, through direnv";
          lspServers = lib.mapAttrs viaDirenv servers;
        }
      );
    in
    {
      programs.claude-code.plugins.devenv-lsp = plugin;
    };
}
