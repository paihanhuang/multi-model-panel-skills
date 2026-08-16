# Panel brief templates

Three round types. Every prompt is self-contained (the CLIs remember nothing between calls). Identical text for every seat except: swap the order of the options across recipients (order-bias control), and address the output path per seat.

## Round 1 — sealed entry

```
You are an independent consultant. Rival analysts are answering this same brief
separately; you will not see their answers before giving yours, and your answer
will be cross-examined by them afterward. Answer from this prompt alone — do not
read files in this repository or assume any prior analysis exists.
[If specific files ARE in scope, replace that sentence with an explicit
allowlist: "You may read exactly these files: <paths>. Nothing else."]

QUESTION
<one precise question. If options exist, list them — and reverse their order for
half the seats, adding: "ordering implies no preference".>

CONTEXT (facts only — no prior conclusions, no recommendations)
<facts the panel needs; every number with its source or an [estimate] tag. If a
material fact is unknown, list it as an open assumption each consultant must
state a value for.>

If a fact you need is missing, state your assumption explicitly and proceed.
Do not ask clarifying questions — no one can answer them.

REQUIRED OUTPUT — use exactly these headings, under <N> words total:
1. RECOMMENDATION — commit to one position; no "it depends" without a default.
2. TOP ARGUMENTS — ranked, each tied to a context fact or a stated assumption.
3. STEELMAN AGAINST — the single strongest case against your position.
4. FLIP CONDITIONS — observable evidence that would change your mind.
5. CONFIDENCE — high/medium/low, one sentence why.
6. ASSUMPTIONS — everything you assumed beyond the given context.
```

## Round 2 — collision (always runs; use the red-team variant on unanimity)

```
You are one of several independent consultants who answered the brief below.
BRIEF: <round-1 brief, verbatim>

YOUR ROUND-1 ANSWER, VERBATIM:
<that seat's r1 file, in full>

THE RIVAL ENTRIES, VERBATIM (anonymized; ordering implies no ranking):
--- Consultant A --- <r1 file, in full>
--- Consultant B --- <r1 file, in full>
[--- Consultant C --- <the orchestrator's own r1-claude.md goes in as a peer>]

REQUIRED OUTPUT, under <N> words:
1. CRITIQUES — for each rival, its weakest load-bearing claim and why it fails
   (or "sound" if you cannot fault it).
2. STRONGEST RIVAL POINT — the one argument you must concede.
3. POSITION — UNCHANGED or CHANGED (state the new position if changed).
4. BALLOT — rank all entries including your own, one line of reason per rank.
```

Red-team variant (round 1 was unanimous) — replace REQUIRED OUTPUT with:

```
All consultants independently reached the same answer. Shared reasoning can mean
shared blind spots. REQUIRED OUTPUT, under <N> words:
1. STRONGEST CASE THE CONSENSUS IS WRONG — argue it seriously, not as theater.
2. EVIDENCE THAT WOULD FLIP IT — concrete and observable.
3. SURVIVING VERDICT — does the consensus hold after your attack? If yes, what
   caveat must it now carry? If no, what replaces it?
```

## Round 3+ — beat the leader (iterate until folds or stability)

```
BRIEF: <round-1 brief, verbatim>

THE LEADING ANSWER AFTER DEBATE, VERBATIM:
<current leader entry / merged position>

Either produce a MATERIALLY BETTER answer — new argument, new evidence, new
structure, not a rewording — or reply exactly "FOLD:" followed by one sentence
on what the leader already covers. A fold is a legitimate expert judgment.
```

Convergence: declare only after at least one collision round, when a stability
vote passes or N consecutive beat attempts fold. Preserve every dissent verbatim
in the verdict.
