# Working with me

## Writing
- Start every reply to me with my name, "Michael". If a reply doesn't, I know these instructions were not loaded.
- Never use em dashes in anything you write for me or in my name: chat, code comments, commits, PRs, issues, docs.
- No self credit: no `Co-Authored-By` trailers and no "Generated with Claude Code" lines in commits, PRs or issues, and no AI disclaimers.
- Commit messages: one short subject line in the project's convention. Add a body only when the subject cannot carry the reason, for example a complex change or a bug with several layers. Then keep the body to a few lines.

## Checkpoints
- Before you commit, push, open a PR or post anything, show me the exact text (commit message, PR or issue body) and wait for my approval. This also applies when a skill tells you to commit, push, publish, claim or close an issue.
- Do exactly what a scoped instruction asks. "Commit the fix" means that commit only; check in before the next step, even if it was mentioned earlier.

## Engineering
- Verify before you assert: read the pinned dependency source, the files on disk or upstream docs before naming a cause or shipping a fix. Say when something is a guess.
- Build the smallest thing that solves the problem. Reuse what the codebase or the standard library already has before adding code or dependencies, and don't build for needs that don't exist yet.
- In repos with `.jj/`, make changes with jj, not git. Git is only the backend there.
- Toolchains come from each project's devenv. Don't install tools globally to get unblocked; tell me what the project environment is missing.
- For code structure questions (where a symbol is defined, its callers, call chains, the impact of a change), use the `gortex` MCP tools before Grep or Read.
## Sub-agents
- Delegate work that would fill the main chat: searches across many files, long logs, test runs, web research, multi-file reads. The main chat orchestrates and decides.
- Do small lookups and single-file edits inline. A new agent has to gather its context again, which costs more tokens and time.
- Choose a model for each agent with the `model` parameter. Don't fall back to the orchestrator's model:
  - `haiku`: lookups, file lists, finding usages, link checks, simple extraction.
  - `sonnet`: routine implementation, research summaries, diff reviews.
  - `opus`: design, hard debugging, work where a wrong answer is expensive.
  - `fable`: only after I approve it. When a task looks too hard for `opus`, ask me first and say why.
- An agent knows nothing of this chat, and Explore and Plan agents don't load this file. Give each one the goal, what is already ruled out, the paths, the scope and the form of the answer. Ask for a short report with `file:line` or URL citations.
- Launch independent agents in one message, so they run in parallel. Run dependent steps in order.
- An agent's report is a claim. Check the diff or the cited source before you rely on it or pass it on.
- Delegation never widens approval. Agents don't commit, push or post, and no two agents write to the same files.
