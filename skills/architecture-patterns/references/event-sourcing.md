# Event sourcing

- **Use when:** history is part of the product or a legal need, such as in a regulated business. Time travel is built in.
- **Signs:** transparency over time, auditability and replay are very important. Replay also strengthens testing, and each series of events can be traced.
- **Too much when:** the need is only an ordinary record of changes. It is costly to build and maintain, and event structures and aggregates are hard to get right.
- **Makes worse:** storage cost, because every event is kept.
- **Staleness:** reads lag writes. The gap may be small, but no transaction spans the two.

Confidence: high. Source: Richards, Ford and Gandhi, chapter 16.
