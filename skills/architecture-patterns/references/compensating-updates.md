# Compensating updates (the owner calls this the saga pattern)

- **Use when:** an async system needs some transactional behavior.
- **Signs:** data consistency is critical across distributed services.
- **Too much when:** the edge cases are not known. Each one is coded by hand, so they should be finite and slow to grow. List them before choosing this.
- **Makes worse:** understanding. It feels like a true transaction but is not one, and that leads to false assumptions. Say so in the design.

Confidence: high. Source: Richards, Ford and Gandhi, chapter 11.
