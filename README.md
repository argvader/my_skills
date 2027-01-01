# my_skills

Engineering and design values as rules and skills that coding agents follow on any project. Works with [Oh My Pi](https://omp.sh) (omp) and Claude Code.

## Values and architecture

| Part | What it does | When it loads |
|---|---|---|
| `RULES.md` | Ten values and one stop rule | Always, including in subagents |
| `rules/no-nested-if-else.md` | Reminds the agent when it writes a nested if/else | When it edits code |
| `skills/architecture-patterns` | Chooses patterns and weighs trade-offs | Design work |
| `skills/interface-design` | Designs and critiques screens and flows | User-facing work |
| `skills/values-review` | Reviews plans and diffs against the values | Reviews |

## Language guides

| Part | What it does | When it loads |
|---|---|---|
| `rules/clojure.md` | Short Clojure and ClojureScript conventions | When working on Clojure files |
| `skills/clojure` | JVM services: Pedestal, Component, next.jdbc, aero, lacinia, kaocha | Backend work |
| `skills/clojurescript` | shadow-cljs, re-frame, Lambda and Slack apps | Front-end and Node work |
| `skills/clj-scaffold-ns`, `clj-component`, `clj-spec` | Generate namespaces, components and specs | On request, or when needed |
| `agents/clojure-pedestal`, `agents/clojurescript-reframe` | Subagents with those skills preloaded | When delegated to |

The architecture skills decide what to build. The language guides cover how to write it.

## How it fits together

The values live in `RULES.md` and not `AGENTS.md` because omp doesn't pass `AGENTS.md` to subagents.

## Install

```sh
git clone https://github.com/argvader/my_skills
cd my_skills
./install.sh           # omp
./install.sh claude    # Claude Code
```

The script links files into `~/.omp/agent` or `~/.claude` and skips anything that already exists there. After that, `git pull` updates every project. Run it again after a pull that adds new files.

In Claude Code, `RULES.md` is linked as `~/.claude/rules/engineering-values.md`, which loads in every project. Rules without `paths:` use omp-only triggers, so they are skipped there.

## Limits

- The nested-if rule is a reminder, not a gate. Add a lint rule to a project's CI to block merges.
- It was tested on TypeScript, Java, Go, Rust and Python. It doesn't detect nesting in C#, Swift, Kotlin or Clojure.
- Project facts such as stack, scale and legal limits belong in that project's own repository.

## Changing it

Add a rule when you correct an agent twice for the same thing. Remove any rule or card that doesn't change results. `skills/architecture-patterns/evals` holds five test questions. With Claude Code installed, run them with and without the skill (this uses billed model calls):

```sh
cd skills/architecture-patterns && claude plugin eval .
```

To add a language, follow the Clojure set: one `skills/<language>` with details in `references/`, and a short `rules/<language>.md` with matching `paths:` and `globs:`. Add an agent only if you delegate that work. Keep company and project names out, because this repository is public.

## Source

Pattern cards record the owner's own opinions. `pattern-inventory.md` summarizes the book's. Chapter references point to *Software Architecture Patterns, Antipatterns, and Pitfalls* by Mark Richards, Neal Ford and Raju Gandhi (O'Reilly, 2026).
