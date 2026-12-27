---
name: clojure
description: >-
  Conventions and patterns for Clojure on the JVM: Pedestal, Stuart Sierra Component,
  next.jdbc, aero, clojure.spec, lacinia GraphQL, kaocha, clj-kondo, the reloaded REPL,
  uberjars and ECS deploys. Use when writing, reviewing, testing, debugging or deploying
  a Clojure backend, or for any deps.edn, module or classpath question. For .cljs files
  and shadow-cljs use the clojurescript skill; for .cljc use both.
---

# Clojure JVM services

**The existing project wins.** Before writing code, read `deps.edn`, `system.clj` and one
neighbouring namespace, and match what you find. The defaults here are for new code and
for projects with no convention of their own.

## Read the reference you need

| Task | Read |
|---|---|
| Routes, interceptors, handlers, error responses | `references/pedestal.md` |
| Components, system map, REPL reset, aero config | `references/component-config.md` |
| SQL, connections, JSONB, UUIDs | `references/database.md` |
| GraphQL schema and resolvers | `references/graphql.md` |
| kaocha, fixtures, `:covers` scenario claims | `references/testing.md` |
| Module layout, uberjar, Docker, ECS | `references/layout-deploy.md` |

To generate files, use `/clj-scaffold-ns`, `/clj-component` or `/clj-spec`.

This skill covers how to write it in Clojure. To decide what to build, such as splitting a
service, caching, CQRS or multi-step workflows, use the `architecture-patterns` skill first.

## Layers

`handler` → `service` → `db`. Each layer calls only the next one.

| Layer | Namespace | Owns |
|---|---|---|
| handler | `<app>.handlers.<domain>` | Parse request, call service, build response. No SQL. |
| service | `<app>.<domain>.service` | Business rules and validation. No HTTP. |
| db | `<app>.db.<domain>` | SQL only. Takes a datasource, returns plain maps. |
| model | `<app>.<domain>.model` | Specs for the domain's data. |

## Style

- kebab-case names; `!` suffix on side-effecting functions; private helpers use `defn-`
  with a `-` prefix (`-opts`). Files use underscores: `order-item` lives in `order_item.clj`.
- Functions under 20 lines. Extract a named helper when longer.
- Flatten nested `if` with `cond`, `case`, `if-let` or a lookup map (V3).
- Prefer `->`, `->>` and `cond->` when data flows through transforms.
- Pure functions by default. Atoms only for true runtime state, and never a global one
  holding a connection: that belongs in a Component.
- Throw `ex-info` with a `:type` in its data. Catch once, at the HTTP boundary.
- Add a `(comment ...)` block with REPL examples where it helps exploration.

## Validation

- `clojure.spec.alpha` at boundaries: request input, DB output, inter-service contracts.
- `s/keys` with `:req-un` / `:opt-un` for unqualified maps.
- `s/valid?` + `s/explain-str` for errors users see. `s/assert` for internal contracts in
  dev only; it does nothing until `(s/check-asserts true)`.
- Do not validate user input with `:pre`. It throws `AssertionError`, which is an `Error`
  with no data map, and it disappears when `*assert*` is false.

## Before claiming done

Run what the project has, from the directory that holds the config:

```bash
clojure -M:test
clj-kondo --lint src test
clojure -M:cljfmt check
```

Also check: no reflection warnings in changed JVM namespaces
(`(set! *warn-on-reflection* true)`), specs at new handler boundaries, and an idempotent
`stop` on every new Component.

Report each command with its result. If a check was not run or the tool is missing, say
so. Never weaken an assertion or silence a linter just to get green.
