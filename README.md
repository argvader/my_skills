# my_skills

Engineering and design values as rules and skills that coding agents follow on any project. Built for [Oh My Pi](https://omp.sh) (omp).

| Part | What it does | When it loads |
|---|---|---|
| `RULES.md` | Ten values and one stop rule | Always, including in subagents |
| `rules/no-nested-if-else.md` | Reminds the agent when it writes a nested if/else | When it edits code |
| `skills/architecture-patterns` | Chooses patterns and weighs trade-offs | Design work |
| `skills/interface-design` | Designs and critiques screens and flows | User-facing work |
| `skills/values-review` | Reviews plans and diffs against the values | Reviews |

The values live in `RULES.md` and not `AGENTS.md` because omp doesn't pass `AGENTS.md` to subagents.

## Install

```sh
git clone https://github.com/argvader/my_skills
cd my_skills && ./install.sh
```

The script links files into `~/.omp/agent` and skips anything that already exists there. After that, `git pull` updates every project.

## Limits

- The nested-if rule is a reminder, not a gate. Add a lint rule to a project's CI to block merges.
- It was tested on TypeScript, Java, Go, Rust and Python. It doesn't detect nesting in C#, Swift or Kotlin.
- Project facts such as stack, scale and legal limits belong in that project's own repository.

## Changing it

Add a rule when you correct an agent twice for the same thing. Remove any rule or card that doesn't change results. `skills/architecture-patterns/evals` holds five test questions. With Claude Code installed, run them with and without the skill (this uses billed model calls):

```sh
cd skills/architecture-patterns && claude plugin eval .
```

## Source

Pattern cards record the owner's own opinions. Chapter references point to *Software Architecture Patterns, Antipatterns, and Pitfalls* by Mark Richards, Neal Ford and Raju Gandhi (O'Reilly, 2026).
