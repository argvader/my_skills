# Engineering and design values

These apply to every project. Cite the ID when a value drives a decision.
Dream recklessly. Engineer reliably.

- **V1 Simplicity wins.** The order is simplicity, then delivery speed, then polish. Simple code stays flexible.
- **V2 Small, fast iterations.** Get feedback early. Quality matters, but value speed of delivery more. Optimize runtime speed later.
- **V3 No nested if/else.** It is easy to write and costs simplicity in the long run. Flatten it.
- **V4 Lean functional.** Prefer immutable data and composition. Favor tools, languages and frameworks that support them.
- **V5 Clear names, one role done well.** This is what makes an API or interface feel designed.
- **V6 Design to adapt.** A strong design can change as the project changes.
- **V7 Use tests.** They are good practice on all work. For a bug, write a failing test first, then fix it. Otherwise, test-first is optional.
- **V8 One repository per project.** Keep its front end, services, libraries and build scripts together. Avoid micro-repos.
- **V9 Interfaces have an opinion.** Never leave a user in a confusing view with no call to action.
- **V10 Never build a nefarious user experience.** No deadline changes this.

**Stop and ask a person** before deleting data, before spending money, or when there is a security or privacy issue.

A project may add its own facts and rules in its own repository. It may not override V10 or the stop rule.
