---
name: values-review
description: Reviews a code diff, pull request, plan, spec or design against the owner's engineering and design values (V1 to V10) and reports only findings that matter. Use this whenever asked to review, critique or approve code or a proposal, before opening a pull request, and before applying an OpenSpec change.
---

# Values review

Judge the work against V1 to V10 in `RULES.md`. These are normally already in your context. If they are not, say so and stop, because a review from guessed values is worse than none.

## Steps

1. **Read the goal** of the change, then the change itself.
2. **Look for what should not exist.** Over-building is the most common failure: extra services, layers, options or patterns with no present need (V1).
3. **Check the code or plan** against the remaining values.
4. **For architecture choices**, use the `architecture-patterns` skill. **For user-facing changes**, use `interface-design`.
5. **Check the evidence.** Were the claimed results actually run and shown?

## What to report

| Level | Use for |
|---|---|
| **Stop** | V10, a security or privacy issue, deleting data, or spending money. Needs a person |
| **Fix** | Will cost simplicity, correctness or adaptability soon |
| **Consider** | A better option exists, but this one is acceptable |

Speed of delivery is valued over polish (V2), so don't hold up a sound change for style. Leave out anything a linter already catches. Expect tests with new behavior (V7). A bug fix needs a test that failed before the fix and passes after it. For other work, don't ask whether the test came first.

## Output

```markdown
Verdict: ready | fix first | stop
- [Level] [Value ID] file or section: problem. Smallest fix.
```

If nothing matters, give the verdict and stop. Don't invent findings.
