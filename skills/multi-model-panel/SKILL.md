---
name: multi-model-panel
description: Use when a question deserves independent perspectives from multiple AI models — the user says "ask the panel", "get second opinions", "brainstorm with codex/grok/antigravity", or a strategy, design, review, or red-team decision would be trusted more if rival models tried to break it first. Also use when the task is to orchestrate external AI CLIs (codex exec, grok, agy) as parallel consultants.
---

# Multi-Model Panel

## Overview

Convene rival AI models — codex (OpenAI), grok (xAI), antigravity (Gemini), plus yourself as a full voting member — as a sealed expert panel: independent written entries first, forced collision second, adjudication with preserved dissent last. Every rule below serves one goal: **decorrelation**. Four models are only worth more than one if the protocol stops them from collapsing into one average one.

## When NOT to convene a panel

```dot
digraph route {
    "Question arrives" [shape=ellipse];
    "Has a checkable true answer?\n(number, date, spec, API)" [shape=diamond];
    "One sourced research pass\n(WebSearch/WebFetch/primary docs)" [shape=box];
    "Panel" [shape=box];
    "Consultant asserts a fact mid-panel?" [shape=diamond];
    "Verify by source or tag [unverified]\nin the deliverable" [shape=box];

    "Panel proceeds on judgment alone" [shape=box];

    "Question arrives" -> "Has a checkable true answer?\n(number, date, spec, API)";
    "Has a checkable true answer?\n(number, date, spec, API)" -> "One sourced research pass\n(WebSearch/WebFetch/primary docs)" [label="yes"];
    "Has a checkable true answer?\n(number, date, spec, API)" -> "Panel" [label="no — judgment"];
    "Panel" -> "Consultant asserts a fact mid-panel?";
    "Consultant asserts a fact mid-panel?" -> "Verify by source or tag [unverified]\nin the deliverable" [label="yes"];
    "Consultant asserts a fact mid-panel?" -> "Panel proceeds on judgment alone" [label="no"];
}
```

Panels establish judgment, never facts. Model memory never corroborates: three models citing the same analyst firm from training data is **one source, not three votes** — never headline a median or majority of model-remembered numbers. The deliverable cites the fetched source; panel figures are at most cross-checks, each labeled web-verified or training-data-with-cutoff.

## When a panel earns its cost

Panel-worthy: strategy and design calls, tradeoffs, plan/code review, red-teaming, naming, "what would rivals say", "what am I missing". A full panel costs 3 CLI calls per round — spend it on questions worth that, and degrade gracefully to whichever CLIs `command -v codex grok agy` finds (disclose any missing seat).

## Protocol

Round files live in `<scratchpad>/panel/<topic>/`: `brief.md`, `r1-claude.md`, `r1-codex.md`, `r1-grok.md`, `r1-antigravity.md`, `r2-*` (collision), `verdict.md`.

**1. SEAL.** Write one self-contained brief (scaffold: references/brief-template.md): facts-only context — no prior conclusions, no mention of who else is on the panel; the question; required output headings; "state assumptions instead of asking clarifying questions" (headless CLIs cannot be answered). Swap the order of the options across recipients to cancel order bias. Forbid repo reads in consult briefs (or allowlist exact files) — the CLIs run inside your repo and will otherwise echo your own prior conclusions back as their opinion. Then write **your own entry** to `r1-claude.md`, finished before you dispatch or read anything. The CLIs are stateless: every round's prompt must restate everything it needs.

**2. DIVERGE.** Dispatch all consultants in one parallel block using the dispatch recipe below, identical brief for all. When results land, `Read` each output file and check it is substantive (`wc -c` — a few hundred bytes against an essay-length ask means truncation or refusal: re-run that seat). A consultant that fails after one retry is dropped and disclosed — never write text under its name.

**3. COLLIDE — unconditional.** This round runs even when round 1 is unanimous, *especially* then: rival models share training data, so agreement without collision is correlation, not corroboration. Each consultant receives the rivals' entries **verbatim from the files** (your summary would re-anchor them), anonymized as Consultant A/B/C to prevent brand deference, and returns named critiques, a steelman of the position it rejects, and a ranked ballot. You collide too, then adjudicate: what survives, what dies, what merges. If round 1 was unanimous, run the collision as a red-team: every consultant must make the strongest case the consensus is wrong and name the evidence that would flip it.

**4. CONVERGE.** Convergence can only be declared after at least one collision round. For contested questions, iterate beat-the-leader rounds until a stability vote passes ("beat the leading answer or fold") or the challenge exhausts — default stop: every remaining seat folds in the same round, or two beat rounds have run, whichever comes first. Adjudicate on merit, not count: a 3–1 split loses if the dissenter holds the only fact-grounded argument.

**5. DELIVER.** The verdict carries: the answer; a per-consultant attribution table; dissent quoted verbatim — the losing argument is information, not noise; every asserted fact source-verified or tagged per the routing rule; killed claims disclosed.

## Dispatch recipe

The CLI writes the file; nobody carries long output in their own words. The relay agents (`codex`, `grok`, `antigravity`) accept an `OUTPUT: <absolute path>` line in the task, redirect the CLI's stdout there, and report only path + exit + bytes + a deterministic tail. If the relays are missing in this project, bootstrap them from references/agent-templates/, or dispatch the CLIs directly with Bash `run_in_background`, one call per seat:

```bash
D=<scratchpad>/panel/<topic>
codex exec --skip-git-repo-check - < "$D/brief-codex.md" > "$D/r1-codex.md" 2>"$D/r1-codex.err"
grok --prompt-file "$D/brief-grok.md"                    > "$D/r1-grok.md"  2>"$D/r1-grok.err"
agy -p "$(cat "$D/brief-agy.md")" --mode plan --dangerously-skip-permissions \
    --add-dir "$PWD" --print-timeout 9m                  > "$D/r1-antigravity.md" 2>"$D/r1-antigravity.err"
```

An inline "here's what codex said" that exists nowhere on disk is not evidence of what codex said: relays instructed to "report verbatim" truncated long outputs 8 times across one production engagement. The file is the record. Per-CLI flags, model selection, JSON output, and quirks: references/cli-cards.md.

## Standing rules

- **Relays are pipes, not brains.** The relay never summarizes, filters, or excerpts by judgment; its report is mechanical (path, exit, bytes, `tail`). Intellectual work happens in the CLIs and in you.
- **Stragglers:** relay timeout is ~10 min; if one seat runs long after the others land, check or stop it rather than blocking, retry once, then proceed with the panel you have — disclosed.
- **Degraded panels are disclosed**, in the verdict, every time: missing CLI, failed seat, skipped round.

## Rationalization table

All of these were observed verbatim in baseline testing. They all mean: stop, fix the phase you're in.

| Excuse | Reality |
|---|---|
| "Views are unanimous / near-unanimous, skip the collision round" | Unanimity is the strongest trigger FOR collision. Shared training data makes instant agreement correlation, not corroboration. |
| "Collision only if they materially disagree" | Then convergence was decided before it was tested. Collide unconditionally. |
| "The relay was told to report verbatim" | Instructed-verbatim relays truncated 8× in production. If the CLI didn't write it to a file, it isn't the record. |
| "Headline = the median of the models' numbers" | Voting launders hallucination into confidence. Fetch the source; the panel never establishes facts. |
| "Two panelists citing the same firm outrank one" | The same firm remembered by two models is one source, not two. |
| "Simple question — I'll form my view after reading theirs" | An entry written after exposure is an echo, not a fourth perspective. Seal first. |

## Red flags

- A consultant's prompt contains another consultant's answer outside a labeled collision round
- You are reading panel output that exists nowhere on disk
- "Unanimous, so synthesize now"
- A number in the verdict whose only support is model agreement
- `r1-claude.md` is empty at dispatch time
- A dropped consultant's view appears in the verdict anyway

## References

- references/cli-cards.md — verified per-CLI invocations, flags, models, structured output, resume patterns
- references/brief-template.md — brief scaffold plus collision-round and red-team-round templates
- references/agent-templates/ — relay agent definitions to bootstrap a fresh project
