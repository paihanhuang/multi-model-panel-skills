# CLI cards — verified invocations (as of 2026-08-16)

Maintenance: these command lines are deliberately mirrored in SKILL.md's dispatch recipe and implemented in references/agent-templates/ (the canonical relay definitions; installed `~/.claude/agents/` and project `.claude/agents/` copies are outputs of install). A flag change updates the cards, the recipe, and the templates together, then re-installs.

Availability check before convening: `command -v codex grok agy` — seat the panel with whatever exists, disclose missing seats in the verdict. Run every call from the project root with a Bash timeout of 600000 ms. All three CLIs are **stateless one-shot processes**: a follow-up prompt must restate everything, including that model's own prior answer verbatim.

## codex — OpenAI Codex CLI (verified 0.147.0)

- Prompt via stdin with `-`, or as an argument. Auth: ChatGPT login.
- Consult (read-only sandbox): `codex exec --skip-git-repo-check - < brief.md > out.md 2>out.err`
- Implementation runs: add `-s workspace-write`.
- Model override: `-m <model>` (default = user's configured top model). Working dir: `-C <dir>`. Structured: `--json`.
- Quirk: appends a token-count footer to output — harmless in captured files.
- Observed failure: a relay reporting "[Awaiting Codex completion]" means the command was never run — re-run it.

## grok — xAI Grok Build CLI (verified 1.0.4, binary `grok`)

- Single-turn headless: `grok -p "<prompt>"` or `grok --prompt-file brief.md > out.md 2>out.err` (prefer `--prompt-file`: no shell-quoting hazards).
- Full agent mode: `grok agent ...`. Write-enabled: `--always-approve`. Isolation: `--worktree`.
- Structured output: `--json-schema '<schema>'`, `--output-format`. Turn cap: `--max-turns`.

## agy — Google Antigravity CLI (verified 1.1.13)

- Prompt must be an ARGUMENT — stdin is ignored; bare `agy -p` prints help. Use `agy -p "$(cat brief.md)"`.
- Consult (genuinely read-only, emits a plan, refuses writes):
  `agy -p "$(cat brief.md)" --mode plan --dangerously-skip-permissions --add-dir "$PWD" --print-timeout 9m > out.md 2>out.err`
- Implementation runs: `--mode accept-edits` instead of `--mode plan`.
- Two flags are NOT optional in headless use:
  - `--dangerously-skip-permissions` — headless auto-DENIES every tool permission without it; even a plain file read returns "no output produced".
  - `--add-dir "$PWD"` — otherwise edits land in `~/.gemini/antigravity-cli/scratch/` instead of the repo. For write tasks, also use absolute paths in the task text.
- `--print-timeout` default is 5m — raise to 9m for essay-length asks.
- Model: default is the user's configured model (Gemini 3.7 Flash High as of writing); `--model gemini-3.1-pro-high` for harder reviews; `agy models` lists all.
- Structured output: `--json-schema '<schema>'` plus `--output-format json`.
- Observed failure: in `--mode plan` it may answer "review the plan and click Proceed" — impossible headless; that task needed `--mode accept-edits`.

## Substantiveness check after every seat

```bash
wc -c out.md   # a few hundred bytes against an essay-length ask = truncation or refusal → re-run that seat once
```

Keep stderr in its own `.err` file — progress noise must not pollute the record.
