# multi-model-panel

A [Claude Code](https://claude.com/claude-code) skill that convenes rival AI models — OpenAI Codex, xAI Grok, Google Antigravity (Gemini), plus Claude itself — as a **sealed expert panel**: independent written entries first, a mandatory collision round second, adjudication with preserved dissent last.

The protocol exists for one reason: **decorrelation**. Four models are only worth more than one if the process stops them from collapsing into one average one. So every seat answers the same brief without seeing any other answer, the collision round runs *even when everyone agrees* (models share training data — instant agreement is correlation, not corroboration), factual questions route to a sourced research pass instead of a model vote, and the losing argument is quoted verbatim in the verdict.

## Install

```bash
git clone https://github.com/paihanhuang/multi-model-panel-skills.git
cd multi-model-panel-skills
./install.sh
```

Or manually — two copies:

```bash
mkdir -p ~/.claude/skills ~/.claude/agents
cp -R skills/multi-model-panel ~/.claude/skills/
cp skills/multi-model-panel/references/agent-templates/*.md ~/.claude/agents/
```

Note: the second copy installs the three relay agents (`codex`, `grok`, `antigravity`) and **overwrites** any existing agents of the same names — that overwrite is the intended upgrade path for the relays' file-capture protocol.

Zero-install alternative: drop `skills/multi-model-panel` into a project's `.claude/skills/` (and the agent templates into its `.claude/agents/`) and the skill is active for anyone working in that repo.

## Prerequisites

The files make the skill *known*; the CLIs make it *possible*. Panel seats are filled by whichever of these binaries exist and are authenticated:

| Seat | CLI | Headless invocation |
|---|---|---|
| OpenAI | `codex` (Codex CLI) | `codex exec` |
| xAI | `grok` (Grok Build CLI) | `grok --prompt-file` |
| Google | `agy` (Antigravity CLI) | `agy -p … --dangerously-skip-permissions --add-dir "$PWD"` |

Check with `command -v codex grok agy`. The skill degrades gracefully and discloses any empty seat, but with none of the three installed you have a panel of one.

## What's inside

```
skills/multi-model-panel/
  SKILL.md                       # the protocol, iron rules, rationalization table, red flags
  references/
    cli-cards.md                 # verified per-CLI invocations, flags, quirks, failure signatures
    brief-template.md            # sealed-entry, collision, red-team, beat-the-leader templates
    agent-templates/             # the three relay agents (haiku "pipes, not brains")
      codex.md  grok.md  antigravity.md
install.sh
```

Two design points worth knowing before reading the skill:

- **Relays are pipes, not brains.** Each relay runs its CLI with stdout redirected to an `OUTPUT:` file and reports only path + exit code + byte count + a deterministic tail. A small relay model physically cannot truncate or summarize a consultant's answer — a failure mode observed eight times in production before this protocol.
- **Panels establish judgment, never facts.** A checkable number gets one sourced research pass; three models remembering the same analyst firm is one source, not three votes.

## Maintenance

One skill, several homes — keep the arrows pointing one way. The **canonical source is this repo's `skills/multi-model-panel/`**: relay behavior lives in `references/agent-templates/`, CLI flags in `references/cli-cards.md`, and the same command lines are deliberately mirrored in SKILL.md's dispatch recipe (an inline recipe shapes agent behavior better than a pointer — that duplication is a feature, not an accident). To change a CLI flag: update the cards, the recipe, and the templates together, then re-run `./install.sh` — everything under `~/.claude/` is an installed copy, never the place to edit.

## Provenance

Distilled from a real multi-model consulting engagement and built test-first per the TDD-for-documentation method: five baseline agents were observed failing without the skill (trusting relay summaries, skipping the collision round on unanimity, headlining vote-medians as facts), the skill was written to counter those observed failures, three skill-loaded agents were verified passing every seam, and the relay protocol was smoke-tested live through all three CLIs.
