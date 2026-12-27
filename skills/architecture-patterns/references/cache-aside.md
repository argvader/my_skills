# Cache aside

- **Use when:** frequent requests return the same information and may become a performance bottleneck.
- **Signs:** common requests for fairly static data.
- **Too much when:** the cache turns into another place that holds state. Cache objects and nouns that are not part of state transitions.
- **Makes worse:** complexity around expiry, stale items, and code that expects an item to be cached when it is not.
- **Staleness:** set it per cached object, based on how soon that object is likely to change.

Confidence: high. Source: Richards, Ford and Gandhi, chapter 8.
