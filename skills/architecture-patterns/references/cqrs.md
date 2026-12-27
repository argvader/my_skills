# CQRS

- **Use when:** changes and queries have different characteristics, or need to flex independently.
- **Signs:** large data with varied access needs, such as a high volume of queries and few updates.
- **Too much when:** simpler data access would be fine. It often is, so check that first.
- **Makes worse:** every data access and change process, plus the infrastructure.
- **Staleness:** a feature of the pattern, managed in the query configuration. Expect eventual consistency.
- **Shape:** one service can handle both commands and queries, or they can be separate. Start with one unless they must flex independently.

Confidence: high. Source: Richards, Ford and Gandhi, chapter 10.
