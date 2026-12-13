{
  den.aspects.development.homeManager =
    { lib, pkgs, ... }:
    let
      guard = pkgs.writeShellApplication {
        name = "mrbandler-text-guard";
        runtimeInputs = [
          pkgs.jq
          pkgs.gnugrep
          pkgs.gnused
        ];
        text = ''
          # a literal em dash would trip this guard on its own source
          emdash=$'\xe2\x80\x94'

          input=$(cat)
          tool=$(jq -r '.tool_name' <<<"$input")
          text=$(jq -r '
            .tool_input as $i
            | if .tool_name == "Bash" then $i.command
              elif .tool_name == "Write" then $i.content
              elif .tool_name == "Edit" then $i.new_string
              elif .tool_name == "MultiEdit" then [$i.edits[].new_string] | join("\n")
              else "" end
            // ""' <<<"$input")

          if [ "$tool" = Bash ] && ! grep -Eq \
            '(git (commit|tag)|jj (describe|commit|new)|gh (pr|issue|release) (create|edit|comment))' \
            <<<"$text"; then
            exit 0
          fi

          block() {
            echo "Blocked by mrbandler-text-guard: $1. Rewrite the text and retry." >&2
            exit 2
          }
          grep -qF "$emdash" <<<"$text" && block "it contains an em dash"
          grep -qiF "co-authored-by" <<<"$text" && block "it contains a Co-Authored-By trailer"
          grep -qF "Generated with Claude Code" <<<"$text" && block "it contains a Claude Code credit line"
          exit 0
        '';
      };

      # settings ask rules override grants, so all VCS rules live here
      grants = ''grants="''${XDG_STATE_HOME:-$HOME/.local/state}/claude-grants"'';

      gate = pkgs.writeShellApplication {
        name = "mrbandler-vcs-gate";
        runtimeInputs = [
          pkgs.jq
          pkgs.gnugrep
          pkgs.gnused
        ];
        text = ''
          ${grants}
          input=$(cat)
          cmd=$(jq -r '.tool_input.command // ""' <<<"$input")
          session=$(jq -r '.session_id' <<<"$input")

          decide() {
            jq -n --arg d "$1" --arg r "$2" '{hookSpecificOutput: {
              hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
            exit 0
          }

          # ponytail: plain grep; an obfuscated command gets past it
          grep -qF claude-grants <<<"$cmd" && decide deny "grants are set by Michael's prompt only"
          at='(^|[;&(]|[^\\]\|)\s*'
          grep -Eq "''${at}git( -C \S+)? push\b.*( -f\b| --force)" <<<"$cmd" && decide deny "force push is never allowed"
          grep -Eq "''${at}(git( -C \S+)? (reset --hard|clean)|jj( -R \S+)? (abandon|op restore))\b" <<<"$cmd" &&
            decide ask "this command throws work away and needs approval every time"

          if grep -Eq "''${at}(git( -C \S+)? push|jj( -R \S+)? git push|gh pr create)\b" <<<"$cmd"; then
            kind=push
          elif grep -Eq "''${at}(git( -C \S+)?|jj( -R \S+)?) commit\b" <<<"$cmd"; then
            kind=commit
          else
            exit 0
          fi

          if grep -qx "$kind" "$grants/$session" 2>/dev/null; then
            decide allow "$kind granted for this session"
          fi
          decide ask "$kind needs approval (type 'grant: $kind' to allow it for this session)"
        '';
      };

      grant = pkgs.writeShellApplication {
        name = "mrbandler-grant";
        runtimeInputs = [
          pkgs.jq
          pkgs.gnugrep
          pkgs.gnused
        ];
        text = ''
          ${grants}
          input=$(cat)
          session=$(jq -r '.session_id' <<<"$input")
          kinds=$(jq -r '.prompt' <<<"$input" | sed -nE 's/^grant: (commit|push)[[:space:]]*$/\1/p')
          [ -z "$kinds" ] && exit 0
          mkdir -p "$grants"
          echo "$kinds" >>"$grants/$session"
          echo "Michael granted for this session: $(echo "$kinds" | tr '\n' ' ')"
        '';
      };

      revoke = pkgs.writeShellApplication {
        name = "mrbandler-revoke";
        runtimeInputs = [
          pkgs.jq
          pkgs.gnugrep
          pkgs.gnused
        ];
        text = ''
          ${grants}
          rm -f "$grants/$(jq -r '.session_id')"
        '';
      };

      manifest = pkgs.writeTextDir ".claude-plugin/plugin.json" (
        builtins.toJSON {
          name = "mrbandler";
          version = "0.1.0";
          description = "Michael's own hooks, skills and commands";
          hooks = {
            PreToolUse = [
              {
                matcher = "Bash|Write|Edit|MultiEdit";
                hooks = [
                  {
                    type = "command";
                    command = lib.getExe guard;
                  }
                ];
              }
              {
                matcher = "Bash";
                hooks = [
                  {
                    type = "command";
                    command = lib.getExe gate;
                  }
                ];
              }
            ];
            UserPromptSubmit = [
              {
                hooks = [
                  {
                    type = "command";
                    command = lib.getExe grant;
                  }
                ];
              }
            ];
            SessionEnd = [
              {
                hooks = [
                  {
                    type = "command";
                    command = lib.getExe revoke;
                  }
                ];
              }
            ];
          };
        }
      );
      plugin = pkgs.symlinkJoin {
        name = "mrbandler-plugin";
        paths = [
          manifest
          ./_mrbandler # skills/
        ];
      };
    in
    {
      home.packages = [ pkgs.ctx7 ];

      programs.claude-code.plugins.mrbandler = plugin;
    };
}
