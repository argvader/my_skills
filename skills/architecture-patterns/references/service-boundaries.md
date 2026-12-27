# Service boundaries

**Default: a few broad services in one project repository.** Start with broader boundaries and subdivide later, because that is easier than merging. Micro-services and micro-repos complicate many things. A monolith is not a vile construct and can be the best architecture.

**Split a service when:**
- it is used across several well-defined domains
- it does too much, or manages cross-cutting concerns

**A service is probably too small when:**
- it relies on many other services
- it is part of many domains

Check its bounded context before changing it. The scope is rarely right the first time.

**Repository:** keep front end, services and libraries together, with scripts that build each component as needed.

Confidence: not recorded. Source: Richards, Ford and Gandhi, chapters 21 and 24.
