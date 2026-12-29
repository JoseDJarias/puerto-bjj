---
name: learn-taste
description: >-
  Turn a session's design corrections into strict project rules, with their
  why, in DESIGN.md, AGENTS.md, a project skill, or a lint/test check.
  Use at the end of a design or UI session when the user asks to remember
  their design feedback, "learn my taste", or capture UI corrections for future
  sessions.
---

# Learning Taste

## Puerto BJJ Stack & Guardrails

- **Project instructions location**: This repository keeps its workspace guidelines in `AGENTS.md` (not `CLAUDE.md`) and project skills in `.agents/skills/`.
- **Transcripts**: Antigravity session transcripts live at `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` if earlier sessions need review.
- **Checks**: Where a violation can be enforced mechanically in this Rails 8 + Tailwind v4 stack, propose a RuboCop / ERB check, Minitest assertion, or CSS token rule rather than prose alone.

Every correction a user makes is taste the agent didn't have. If it isn't written down, the next session makes the same mistake and the user corrects it again. This skill finds those corrections, turns each one into a rule with its reason, and writes it where the next agent will read it.

It does one thing: write rules. It never changes component/view code, and it never adds a rule the user didn't express.

## Hard Rules

1. **Only the user's taste.** Every rule traces back to something the user said, edited, or confirmed. Never add a rule because it seems like good practice. That's your taste, and your taste is what the user was correcting.
2. **Never invent a why.** If the user gave no reason, propose one marked *inferred* and get it confirmed before writing. A wrong why is worse than none: the next agent extends the reasoning to cases it doesn't fit.
3. **Propose, then stop.** Present every candidate and write only what the user approves. A wrong rule repeats in every future session, exactly like the mistake would have.
4. **A check beats a sentence.** If a violation can be found by matching code (a banned value, a raw hex instead of a token, a forbidden property), propose a lint rule, a token restriction, or a test. A check runs every time. A sentence in a long file gets skipped when the agent's context is full.
5. **Write for an agent that wasn't here.** No "like we discussed" or "the card from earlier". Name the class of component, the value, the token, the file.

## Workflow

### Phase 1: Collect corrections

Read the current conversation from the first turn. If the user names earlier Antigravity sessions, read their `transcript.jsonl` files too.

Explicit corrections are the minority. Look for all five signals:

| Signal | Example | What it tells you |
| --- | --- | --- |
| Explicit correction | "No, semi-transparent shadow, not a border" | The rule, often with the why |
| Silent edit | User changed `duration-300` to `duration-150` in an ERB file you wrote | Your default was wrong and their value is the rule. Find these via file notices or `git diff` |
| Repeated nudge | "Smaller." → "Still too big." → "Ok" | Your default was off by the total distance. Record where they landed, not the steps |
| Revert or rejection | "Undo that", picking variant B over A, deleting something you added | What not to do. The why is usually missing, so it goes to Phase 3's questions |
| Confirmed non-obvious choice | "Yes, keep the icon outside the button" | A choice a fresh agent might not repeat. Record it only if a fresh agent would plausibly do otherwise |

For each one, capture the user's exact words (or the diff), what you had done, what they wanted instead, and any reason they gave.

Skip what isn't taste: functional bugs, content specific to one screen, and corrections to your understanding of the task.

**Completion criterion:** every turn has been read, and every correction is listed with its source quote or diff.

### Phase 2: Filter

Walk every correction through this tree:

```
Would a fresh agent building a DIFFERENT view/component in this repo make the same mistake?
├── No (a one-off: this campaign's color, this page's layout) → Skipped
└── Yes
    ├── Does an existing rule cover it? Check DESIGN.md, AGENTS.md, and .agents/skills/*.
    │   ├── Yes, and it says the same thing → The rule failed. Rewrite it stricter
    │   │   (a number, a token, "never") instead of adding a duplicate.
    │   ├── Yes, and it contradicts → Conflict. Show both; the user picks.
    │   └── No → continue
    ├── Can a violation be found by matching code? → Check candidate.
    │   Keep a one-line rule too, so the why is recorded somewhere.
    └── Did the user say it applies everywhere, not just here? → Ask whether to put it in ~/.gemini/config/skills/ or global rules.
        Otherwise it's a project rule.
```

**Completion criterion:** every Phase 1 correction ends as Skipped, Rewrite, Conflict, Check candidate, or a rule to generalize.

### Phase 3: Generalize and find the why

Pick the narrowest level that would have prevented the mistake on the next, different component:

| Level | Example | Verdict |
| --- | --- | --- |
| Instance | "The booking card gets a subtle white/10 border, not a heavy solid one" | Too narrow: it only protects this card |
| Class | "Raised cards/popovers separate from `--color-brand-900` using `border-white/10` + subtle shadow, never high-contrast solid borders" | Write this |
| Universal | "Never use borders" | Too broad: breaks inputs, dividers, tables |

If the same correction came up on two or more different views/components, that's evidence for the class level. If two levels both seem right, ask.

Write the rule strictly: values and token names from this codebase (`app/assets/tailwind/application.css`, `AGENTS.md`), "always" or "never", no "prefer" or "try to". Use softer wording only when the user framed it as a preference.

Then the why. Use the user's reason, in their words, when they gave one. Otherwise write your best candidate, mark it *inferred*, and put it in the questions for the user.

**Self-test before proposing:** read only the rule and its why, then picture the original task. Would an agent that knows nothing else produce what the user wanted? If it could still produce the wrong version, the rule is too vague. Add the value, the token, or the exception.

**Completion criterion:** every kept rule has a level and a why marked as the user's or *inferred*.

### Phase 4: Decide where it goes

```
Check candidate?
├── Yes → lint rule, test assertion, or CSS token restriction, plus a one-line rule in DESIGN.md
└── No
    ├── Is DESIGN.md's section for this aspect over ~40 lines, AND relevant to only some tasks
    │   (motion rules don't matter when building a settings form)?
    │   └── Yes → move the whole section into a project skill under .agents/skills/ and leave a one-line pointer in DESIGN.md
    └── Default → DESIGN.md at the repo root, under the matching section:
        Surfaces · Color · Typography · Spacing & layout · Motion · Interaction · Copy
```

Create `DESIGN.md` at the repo root or the section if it's missing.

**Make sure it gets read.** A `DESIGN.md` that no agent loads changes nothing. If `AGENTS.md` does not point to it yet, propose adding this line to `AGENTS.md`: `Before building or changing UI, read DESIGN.md.`

Entry format:

```md
## Surfaces

- **Raised surfaces (cards, popovers, menus) use `border-white/10` + shadow, never a heavy solid border.**
  Why: a heavy solid border makes a dark-mode surface look flat and noisy; subtle semi-transparent separation preserves hierarchy.
  <!-- 2026-12-16: "no, semi-transparent border/shadow, not a solid border" -->
```

*(Note: comments inside `DESIGN.md` are fine; never put HTML comments inside `.erb` templates.)*

### Phase 5: Report and stop

Present the report below, then stop.

### Phase 6: Write on approval

Write only the approved items. Show the resulting diff of `DESIGN.md` (and any skill or `AGENTS.md` edit). For a check, implement it and run it across the codebase. If it flags existing code, report the count and ask whether to make it a warning or fix the violations. Never fix component/view code without asking.

## Required Output Format

### Rules to add

| # | You said | Rule | Why | Where |
| --- | --- | --- | --- | --- |
| 1 | "no, semi-transparent shadow, not a border" | Raised surfaces use subtle semi-transparent borders/shadows, never heavy solid borders | Heavy borders look flat and noisy on dark surfaces | `DESIGN.md` › Surfaces |
| 2 | Changed `duration-300` → `duration-200` in `_dropdown.html.erb` | Dropdowns open in 200ms | *inferred:* 300ms felt sluggish on a surface opened many times a day | `DESIGN.md` › Motion |

### Needs your answer

Each *inferred* why, each ambiguous generalization level, and each global-or-project question. One line each, with your recommendation.

### Conflicts

The existing rule, the new correction, and which one you'd keep.

### Make it a check

Each check candidate with its exact implementation (the test or grep/lint rule), and what it would flag in the current codebase.

### Skipped

One line per skipped correction and why, so the user can override.

Close with: "Say `write all` or `write 1, 3`, and answer the questions above."

If the session had no taste corrections, say so in one line. That's a good result, not a failure.

## Invocation Variants

| Invocation | Behavior |
| --- | --- |
| `learn-taste` | Current session, full workflow, stop at the report |
| `learn-taste <sessions>` | Also read the named or most recent N session transcripts |
| `write all` / `write 1, 3` | Write the approved items from the last report |
| `learn-taste prune` | Read `DESIGN.md` and propose merges for duplicates, fixes for contradictions, and stricter wording for vague rules. Same propose-then-stop rule |

---

Adapted from Emil Kowalski's skills (`emilkowalski/skills`, MIT License). Original docs: https://aiforui.dev/skills/learn-taste
