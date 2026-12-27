# Explicit workflow state

- **Use when:** a distributed system involves external workflows and processes.
- **Signs:** workflows are highly decoupled, but reporting or operations need some sequence or overall governance.
- **Too much when:** many of the services are updating the state.
- **Makes worse:** coupling. Every service implementation shares knowledge of the same state metadata.

Confidence: high. Source: Richards, Ford and Gandhi, chapter 17.
