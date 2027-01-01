---
name: architecture-patterns
description: Chooses software architecture patterns and weighs their trade-offs using the owner's own judgment. Covers orchestration vs choreography, sagas and compensating updates, workflow state, caching, CQRS, event sourcing, backend for frontend, and how many services to run. Use this whenever a task designs or changes how parts of a system work together, such as multi-step processes, partial failures, slow reads, audit history, splitting a service, or writing an OpenSpec design, even if no pattern is named.
---

# Architecture patterns

Pick the simplest design that solves the problem in front of you. The owner is fond of choreography, CQRS and event sourcing, but fondness is not a reason to use one. Each needs a sign from its card, because each adds complexity that someone must maintain.

## Steps

1. **State the problem in one sentence**, without naming a pattern.
2. **Start with the plain option**: ordinary data access in an existing service. Say what breaks if you stop there. If nothing breaks, recommend it and finish.
3. **Read the matching cards** below. Read only those that fit.
4. **Compare at least two options**, counting the plain one. Say what each makes worse.
5. **Recommend one** and name the sign in this project that justifies it.
6. **Record the decision** using the format below. If the design raises a security or privacy issue, or needs data deleted or money spent, stop and ask.

## Which card to read

| Situation | Card |
|---|---|
| A process spans several services | [orchestration-choreography](references/orchestration-choreography.md) |
| Someone must see where a distributed workflow stands | [explicit-workflow-state](references/explicit-workflow-state.md) |
| An async step fails after earlier steps succeeded | [compensating-updates](references/compensating-updates.md) |
| The same reads repeat and are slow | [cache-aside](references/cache-aside.md) |
| Reads and writes have different shapes or loads | [cqrs](references/cqrs.md) |
| History, audit or replay matters | [event-sourcing](references/event-sourcing.md) |
| Web, mobile, wearable or other clients need different things | [backend-for-frontend](references/backend-for-frontend.md) |
| Splitting, merging or counting services | [service-boundaries](references/service-boundaries.md) |

If no card fits, or you are evaluating an existing design, read the [pattern inventory](references/pattern-inventory.md). It lists the book's pros and cons for 33 patterns, antipatterns and pitfalls, by decision and by capability. Cards win where they disagree with it. If nothing there fits either, say so and solve the problem directly. Don't stretch a pattern to cover it.

## Decision format

Put this in the project's design record, such as OpenSpec's `design.md`:

```markdown
### Decision: <what was chosen>
- Problem:
- Options compared: <plain option>, <option>
- Chosen because: <sign in this project>, <value ID if one applies>
- Makes worse:
- Would change this decision:
```

The cards hold the owner's opinions, not a full reference. Use general knowledge for implementation details, and label it as such where it disagrees with a card.
