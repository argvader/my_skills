# Pattern inventory: pros and cons from the book

What Richards, Ford and Gandhi say about all 33 patterns, antipatterns and pitfalls in *Software Architecture Patterns, Antipatterns, and Pitfalls* (O'Reilly, 2026), chapters 3 to 35. This is the book's view, paraphrased. The cards hold the owner's view, and **where they disagree, the card wins**.

Use it to find candidates, to fill in "Makes worse", and to check a design for antipatterns. Being listed here is not a reason to use a pattern.

## Reading it fairly

- **Check "Compared with".** Each pro and con is relative to that baseline. Cache aside is compared with no cache, but read-through is compared with a cache the application manages.
- **Don't add up or compare ratings across chapters.** The book's star ratings are experience-based estimates, and the same option is rated differently in different chapters. They are left out here on purpose.
- **Weigh only the capabilities this project needs.** A pro nobody needs is still paid for in the cons.
- **Measure after choosing.** The "Check" columns say what to watch.

## Coordinating a process across services

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Choreography (9) | Orchestration | Scale, responsiveness, availability and fault tolerance; new listeners are easy to add | Error handling is spread across services; harder to debug and keep data consistent; services learn about each workflow | Scale matters and the workflow is fairly simple | Workflows that never finish; one service becoming a hub |
| Orchestration (27) | Choreography | One home for state, errors and edge cases; simpler domain services; easier debugging | Bottleneck and single point of failure; more coupling; slower; contracts tend to grow | There are many branches, errors or boundary conditions | Services calling each other behind the orchestrator |
| Front controller (19) | Pure choreography | State, error handling and debugging improve without a separate orchestrator | The first service gets a second job and becomes a bottleneck; takes on drawbacks of both styles | Mostly choreographed, but something must hold state | Every service reports its state |
| Compensating updates (11) | Not handling atomicity | Mimics all-or-nothing across services | Hand-coded edge cases; slower; the undo itself can fail and leave data in an unknown state | Atomicity must span services and the work can't move into one | Data really is restored after a failure |
| Service sharding (30) | An atomic workflow across services | Removes the distributed transaction; better consistency, scale, simplicity and testing | Not always possible; larger services; harder to adapt; can break bounded contexts | The work splits so that one service instance can own each whole transaction | Atomic work creeping back outside the service |

Two choices change these trade-offs as much as the pattern does:

- **Synchronous or asynchronous.** Synchronous makes consistency, debugging and error handling easier. Asynchronous is better for nearly everything operational.
- **Atomic or eventually consistent.** Atomic improves data correctness at the expense of almost everything else. Atomic combined with choreography is among the hardest combinations, so try service sharding or orchestration first.

## Knowing where a workflow stands

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Cross-cutting state (13) | State kept in a domain service | Consistent workflow state; domain services stay generic; easier testing | The state holder must be available too; more parts | No natural place holds the state | Every service emits its changes |
| Explicit workflow state (17) | No tracking | Clear, deterministic state; easiest to test | Every service changes and is coupled to the state channel; the two writes can drift apart | State must be reliable and you can change the services | A registry of services that must report |
| Implicit workflow state (22) | No tracking | Services stay untouched; state is inferred from existing events | Inference is complex; breaks quietly when events change or arrive out of order | You can't or won't change the services | Event contract changes; out-of-order events |

## Designing events and contracts

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Data-based contract (14) | Key-based | Consumers need no lookup; faster, scales better, easier to extend | Payloads can go stale; bandwidth; versioning | Each service owns its database, or events cross domains | Bandwidth, unused fields, contract churn |
| Key-based contract (23) | Data-based | Always the latest data; tiny, stable contracts | A lookup for every event; loads the database; poor fit when another service owns the data | Consumers share a database and freshness matters | Query time, connection waits |
| Contextual events (12) | One event with outcome flags | Only interested services react; clearer workflows; less testing | More events and topics to manage | A step has several possible outcomes | Use it everywhere or not at all; mixing confuses |
| Extensible events (18) | No event until someone listens | New services attach without changing old ones | Event noise; future data needs are a guess | New consumers are likely | Which events nobody consumes |

## Message reliability, order and volume

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Async chain of persistence (6) | Non-persistent messages, auto-acknowledged | Messages aren't lost | Slower at every step; possible duplicates; all teams must comply | Losing a message is unacceptable | Kill the broker or a consumer and look for gaps |
| Workflow event (35) | The consumer fixes errors itself | Errors don't block normal traffic; repair logic is separate | Order is lost; more queues and screens | Async errors are frequent and serious | Share of errors fixed without a person |
| Ambulance (3) | Priority set in the message header | Urgent messages go first without starving the rest | Order is lost; extra queue and threads | Urgent messages come often and in bursts. Its Carpool variant keeps normal messages in order | Burst frequency, urgent delay |
| Supervisor consumer (33) | A fixed number of consumers | Consumers scale inside one instance; quick to react | Order is lost; thread and memory exhaustion | A queue backs up and order doesn't matter | Queue depth, memory, threads |
| Thread delegate (34) | One ordered consumer | Keeps order within a context and still scales | Very complex; costly; hard error handling | Order and volume both matter, and messages have a context such as customer | Error rate, thread saturation |
| Multi-broker (25) | One broker for everything | Much higher throughput | First-in-first-out order is lost; licence and running cost | One broker is saturated. The book puts that near 4,000 persisted messages a second; measure your own | Queue depth |
| Domain broker (15) | One broker for everything | Failures, scaling and security are isolated by domain | More brokers to run; workflows are harder to trace | Domains differ in load, risk or compliance | Services publishing to another domain's broker |

## Storing and reading data

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Cache aside (8) | No cache | Faster reads; protects the database; control per item | Stale data; cache logic in the application; stampedes on a miss | Reads dominate and some staleness is fine | Works with the cache switched off |
| Read-through/write-through (29) | A cache the application manages | Better consistency; simpler application code | Less control over what is cached and how long; the cache becomes critical | Reads dominate and consistency matters | Cache availability and latency |
| CQRS (10) | One model and one store | Reads and writes scale and are tuned separately | Very complex; costly; reads lag; users may not see their own writes | Read and write loads really differ and simpler options failed | Lag, drift, failed syncs |
| Event sourcing (16) | A store that overwrites | Full history, replay and audit | Extremely complex; storage grows; event versioning; conflicts with deletion rights such as GDPR | History is a legal or product need | Aggregate boundaries, event versions, lag |

Caching also depends on where the cache lives. In-process is fast but inconsistent across instances, remote is consistent but adds hops and a shared failure point, and replicated is fast but costly and complex.

## Shaping clients and shared concerns

| Pattern (chapter) | Compared with | Pros | Cons | Choose it when | Check |
|---|---|---|---|---|---|
| Backend for frontend (7) | One backend for all clients | Each client evolves, deploys and fails alone | Duplicated code; an extra hop; cost per backend | Clients have clearly different needs | Clients bypassing their backend |
| Nexus (26), such as a service mesh | No mesh | Logging, monitoring and similar live in one place; domain code stays clean | Infrastructure cost; more parts; domain logic can leak in | Many microservices share the same operational needs | Domain logic in the mesh |

## Antipatterns and pitfalls

The book's distinction: an antipattern has some real upside, and a pitfall has none that lasts.

| Name (chapter) | Why teams fall in | What it costs | Signs | Way out |
|---|---|---|---|---|
| Architecture by implication (4), antipattern | Cheap and quick to start; fine for a small, simple system | Nearly every capability as the system grows | Changes take longer; errors rise | Decide the needed capabilities before building |
| Stovepipe (32), antipattern | Bolting on features is fast and cheap | The same, but gradually | A change breaks unrelated parts | Revisit the architecture as behavior is added |
| Architecture sinkhole (5), antipattern | Strict layers are clean, testable and easy to change | Extra latency and work when layers only pass requests on | Many requests with no logic in a layer | Open chosen layers, and document which and why |
| Overcentralization (28), antipattern | One source of truth; consistent data | Agility, scale, availability and, ironically, reuse | The shared thing changes often and changes ripple | Centralize only what is stable; put interfaces around it |
| Stamp coupling (31), antipattern | One simple message for all; easy to extend | Bandwidth; consumers break over fields they don't use | Large payloads, high volume, mostly unused fields | Specific contracts. Often acceptable when small and low volume |
| Grains of sand (21), pitfall | Promise of scale and fault tolerance per function | Cost, consistency, simplicity, delivery speed | One request needs many services | Start coarse, split on evidence |
| Microservice all the things (24), pitfall | Microservices' good reputation | Cost, consistency, simplicity | Parts that need no special scale are still microservices | Start with coarse domain services and split only some |
| Frozen caveman (20), pitfall | Past success feels safe | Technical debt; poor fit to the problem | The reason given is a past project, not this one | Compare options against today's needs |

**Splitting or merging a service (chapter 21).** Reasons to split: unrelated functions, parts that change at different rates, different scale, a part that keeps failing, different security needs, or expected new variants. Reasons to merge: updates that must be atomic, tightly related data, shared code that changes often, or services that always work together. Weigh both lists.

## Find a pattern by capability

Taken from the book's metadata for each pattern. Antipatterns and pitfalls are left out.

| Capability | Improved by | Degraded by |
|---|---|---|
| Adaptability | Backend for frontend, Choreography, Cross-cutting state, Data-based contract, Extensible events, Nexus | Explicit workflow state, Front controller, Implicit workflow state, Key-based contract, Orchestration, Service sharding |
| Agility | Backend for frontend, Extensible events | — |
| Auditability | Event sourcing | — |
| Availability | Backend for frontend, Choreography, CQRS, Domain broker | Cross-cutting state, Front controller, Orchestration |
| Bandwidth usage | Key-based contract | Data-based contract, Extensible events |
| Cost | — | Backend for frontend, CQRS, Domain broker, Event sourcing, Multi-broker, Nexus, Thread delegate |
| Data consistency | Async chain of persistence, Compensating updates, Cross-cutting state, Front controller, Key-based contract, Orchestration, Read-through/write-through, Service sharding | Cache aside, Choreography, CQRS, Data-based contract, Event sourcing |
| Data integrity | Async chain of persistence, Compensating updates, Cross-cutting state, Front controller, Key-based contract, Orchestration, Service sharding | Cache aside, Choreography, CQRS, Data-based contract, Event sourcing |
| Debuggability | Event sourcing, Front controller, Orchestration | Choreography |
| Deployability | Backend for frontend, Extensible events | — |
| Domain alignment | Choreography, Domain broker, Service sharding | Cross-cutting state, Explicit workflow state, Front controller, Implicit workflow state, Orchestration |
| Elasticity | Cache aside, Choreography, CQRS, Contextual events, Data-based contract, Domain broker, Multi-broker, Service sharding, Supervisor consumer, Thread delegate, Workflow event | Async chain of persistence, Compensating updates, Front controller, Key-based contract, Orchestration |
| Error handling | Backend for frontend, Front controller, Orchestration, Workflow event | Choreography, Thread delegate |
| Evolvability | Backend for frontend, Choreography, Cross-cutting state, Data-based contract, Extensible events, Nexus | Explicit workflow state, Front controller, Implicit workflow state, Key-based contract, Orchestration, Service sharding |
| Fault tolerance | Async chain of persistence, Backend for frontend, Choreography, CQRS, Domain broker | Front controller, Orchestration |
| Flexibility | Backend for frontend, Cache aside, CQRS, Domain broker | Read-through/write-through |
| Maintainability | Backend for frontend, Extensible events, Nexus | CQRS |
| Message processing order | Thread delegate | Ambulance, Multi-broker, Supervisor consumer, Workflow event |
| Modularity | Domain broker | — |
| Responsiveness | Ambulance, Cache aside, Choreography, CQRS, Data-based contract, Multi-broker, Supervisor consumer, Thread delegate, Workflow event | Async chain of persistence, Backend for frontend, Compensating updates, Front controller, Key-based contract, Orchestration |
| Reusability | Choreography, Nexus | Backend for frontend, Front controller, Orchestration |
| Scalability | Cache aside, Choreography, CQRS, Contextual events, Data-based contract, Domain broker, Multi-broker, Service sharding, Supervisor consumer, Thread delegate, Workflow event | Async chain of persistence, Compensating updates, Front controller, Key-based contract, Orchestration |
| Simplicity | Backend for frontend, Read-through/write-through, Service sharding | Ambulance, Cache aside, CQRS, Compensating updates, Contextual events, Cross-cutting state, Domain broker, Event sourcing, Explicit workflow state, Extensible events, Implicit workflow state, Multi-broker, Nexus, Supervisor consumer, Thread delegate, Workflow event |
| Testability | Backend for frontend, Contextual events, Cross-cutting state, Event sourcing, Explicit workflow state, Extensible events, Implicit workflow state, Nexus, Service sharding | CQRS |
| Throughput | Ambulance, Choreography, CQRS, Contextual events, Data-based contract, Multi-broker, Supervisor consumer, Thread delegate, Workflow event | Async chain of persistence, Compensating updates, Front controller, Key-based contract, Orchestration |
| Workflow | Contextual events, Explicit workflow state, Front controller, Implicit workflow state | — |

Source: Richards, Ford and Gandhi, chapters 3 to 36.
