{
  den.aspects.development.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      direnvEnv = {
        type = "command";
        command = ''[ -n "$CLAUDE_ENV_FILE" ] && ${lib.getExe config.programs.direnv.package} export bash > "$CLAUDE_ENV_FILE" || true'';
      };

      # drop the colocated section: it says to use git checkout
      jujutsuSkill = pkgs.runCommandLocal "jujutsu-skill" { } ''
        cp -r ${
          pkgs.fetchFromGitHub {
            owner = "danverbraganza";
            repo = "jujutsu-skill";
            rev = "85a8376a3a0d5cf16ecb9b0fb0f3f48a48ce62c2";
            hash = "sha256-+6xM0G/o9qHLdDogFAWI96t3lYK5h26iXyN/IPU1xC0=";
          }
        }/jujutsu $out
        chmod -R u+w $out
        sed -i '/^### Switching Between jj and git/,/^### Pushing Changes/{/^### Pushing Changes/!d}' $out/SKILL.md
        ! grep -q 'git checkout' $out/SKILL.md
      '';

      # no license: personal use only
      llmCouncil = pkgs.fetchFromGitHub {
        owner = "aiwithremy";
        repo = "claude-skills-llm-council";
        rev = "55ee36e89e0f3f780099ac50332fbb3ec8d14738";
        hash = "sha256-EV4hraelqsgpBmmP8v7lvaDHmLAkCwXicXphkple+6s=";
      };
    in
    {
      programs.claude-code = {
        enable = true;

        mcpServers.nixos.command = lib.getExe pkgs.mcp-nixos;

        # the Thymer desktop app serves this while it runs
        mcpServers.thymer = {
          type = "http";
          url = "http://127.0.0.1:13100";
        };

        context = ./_claude-code/CLAUDE.md;

        outputStyles.absolute = ./_claude-code/output-styles/absolute.md;

        skills.jujutsu = jujutsuSkill;
        skills.llm-council = llmCouncil;

        settings = {
          outputStyle = "Absolute";

          model = "claude-opus-5-6";
          fallbackModel = [ "sonnet" ];
          effortLevel = "medium";
          promptCacheTtl = "1h";
          showThinkingSummaries = true;

          inputNeededNotifEnabled = true;
          dialogExpiry = "never";

          theme = "dark-ansi"; # Stylix sets the terminal ANSI colors
          timeFormat = "24-hour";
          spinnerTipsEnabled = false;
          feedbackSurveyRate = 0;
          cleanupPeriodDays = 90;
          autoMemoryEnabled = false;

          skillOverrides = lib.genAttrs [
            "docx"
            "pptx"
            "xlsx"
            "docs"
            "google-workspace"
            "morning"
            "import-memory"
            "computer-use"
            "skill-creator"
          ] (_: "off");

          agentPushNotifEnabled = true;

          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };

          statusLine = {
            type = "command";
            command = "bash ${./_claude-code/statusline.sh}";
          };

          # bare /path here means ~/.claude; use ~/ or **/
          permissions = {
            defaultMode = "auto";
            disableBypassPermissionsMode = "disable";
            allow = [
              "WebFetch(domain:*)"
              "WebSearch"
            ];
            deny = [
              "Edit(~/.local/state/claude-grants/**)"
              "Read(~/.ssh/**)"
              "Read(~/.aws/**)"
              "Read(~/.config/gh/**)"
              "Read(~/.config/opnix/**)"
              "Read(~/.local/share/opnix/**)"
              "Read(**/.env)"
              "Read(**/.env.*)"
            ];
          };

          hooks = {
            SessionStart = [ { hooks = [ direnvEnv ]; } ];
            CwdChanged = [ { hooks = [ direnvEnv ]; } ];
          };

          extraKnownMarketplaces = {
            neoeinstein-plugins.source = {
              source = "github";
              repo = "neoeinstein/claude-plugins";
            };
            ponytail.source = {
              source = "github";
              repo = "DietrichGebert/ponytail";
            };
            trailofbits.source = {
              source = "github";
              repo = "trailofbits/skills";
            };
            humanizer.source = {
              source = "github";
              repo = "blader/humanizer";
            };
            gm-apprentice.source = {
              source = "github";
              repo = "AntTheLimey/gm-apprentice";
            };
            impeccable.source = {
              source = "github";
              repo = "pbakaus/impeccable";
            };
            heydamir.source = {
              source = "github";
              repo = "heydamir/unslop";
            };
          };

          enabledPlugins = {
            "mattpocock-skills@claude-plugins-official" = true;
            "security-guidance@claude-plugins-official" = true;
            "ponytail@ponytail" = true;
            "remember@claude-plugins-official" = false;

            "rust-best-practices@neoeinstein-plugins" = true;
            "rust-review@trailofbits" = true;
            "mutation-testing@trailofbits" = true;
            "property-based-testing@trailofbits" = true;

            "skill-creator@claude-plugins-official" = true;
            "plugin-dev@claude-plugins-official" = true;
            "chrome-devtools-mcp@claude-plugins-official" = true;
            "frontend-design@claude-plugins-official" = true;
            "impeccable@impeccable" = true;
            "unslop@heydamir" = true;
            "humanizer@humanizer" = true;
            "gm-apprentice@gm-apprentice" = true;

            "engineering@synced" = false;
          };
        };
      };
    };
}
