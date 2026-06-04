---
name: refactor-simplify
description: Refactor code for simplicity — remove duplication (DRY), simplify logic, and split large files into smaller focused units. Use when code is repetitive, files are too big, logic is convoluted, or the user asks to clean up / simplify / refactor. Behavior-preserving only.
---

# Refactor & Simplify

Make code simpler, smaller, and duplication-free. Preserve external behavior exactly.

## Use when
- Logic is duplicated across functions/files
- A file is too large or does too many things
- Logic is convoluted, deeply nested, or over-engineered
- User asks to "clean up", "simplify", "refactor", "split", or "DRY"

## Do NOT use when
- The task adds features, fixes bugs, or changes APIs (that's a rewrite — note bugs separately, don't fix them here)
- No way to verify behavior is unchanged and the user wants it untested

## Rules
1. **DRY.** 3+ copies of a pattern → one named function/module. Do not merge code that is only coincidentally similar and may evolve separately.
2. **Smaller files.** One file = one cohesive responsibility. Split god-files by concern (types / logic / IO / config).
3. **Less nesting.** Early returns and guard clauses over deep `if`.
4. **Clearer logic.** Replace clever with clear. Delete dead code, unused params, redundant branches.
5. **Single responsibility.** Each function does one thing; its name reveals intent.
6. **Behavior preserved.** No new features, no bug fixes, no API changes unless requested.

## Workflow
1. **Read** the code and match its existing conventions/style.
2. **Find smells**: duplication, long files/functions, deep nesting, repeated literals, dead code.
3. **Establish a safety net.** If tests exist, run them before. If none, tell the user the refactor is unverified or add characterization tests first.
4. **Refactor in small steps** — one transformation at a time, each reviewable.
5. **Verify** build/tests/linter after each meaningful step; diff must be behavior-neutral.
6. **Report** what changed, why it's simpler, and any risk.

## Done when
- Duplication removed without forcing unrelated code together
- Large files split by responsibility, imports clean
- Nesting reduced via guard clauses
- Dead code / unused params / redundant branches gone
- Names reveal intent
- Tests pass before and after; diff is minimal
