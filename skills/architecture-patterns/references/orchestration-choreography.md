# Orchestration and choreography

**Default: choreography.** Services stay decentralized and autonomous, which fits a functional style built on composition.

| | Choreography | Orchestration |
|---|---|---|
| Use when | Services can act on their own | The business is highly regulated and needs traceability, the process has a strict SLA, or the workflow has many error and edge cases |
| Why | Services compose freely | One place oversees the process, handles its errors and edge cases, and can make adjustments |
| Avoid when | The flow needs a critical audit trail | No sign above applies |
| Makes worse | Overseeing the whole process | The orchestrator becomes a complexity and process bottleneck as paths and controls are added |

**Seen in practice:** an orchestrator that kept gaining paths and controls until it became the bottleneck. If an existing orchestrator keeps growing, raise it in review.

Confidence: used both. Source: Richards, Ford and Gandhi, chapters 9 and 27.
