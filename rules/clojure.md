---
description: Clojure and ClojureScript conventions. Read before writing or reviewing .clj, .cljs, .cljc or .edn files.
# Claude Code reads paths; omp reads globs. Keep the two lists the same.
paths:
  - "**/*.clj"
  - "**/*.cljs"
  - "**/*.cljc"
  - "**/*.edn"
globs:
  - "**/*.clj"
  - "**/*.cljs"
  - "**/*.cljc"
  - "**/*.edn"
---

# Clojure/ClojureScript Rules

## Clojure Style

- **Naming**: kebab-case everywhere. Suffix `!` on functions with side effects. Prefix `-` on private helpers.
- **Namespace structure**: layer namespaces as `handler` → `service` → `db`. Keep one concern per namespace.
- **Function size**: keep functions under 20 lines. If longer, extract a named helper.
- **Threading**: prefer `->`, `->>`, `cond->` over intermediate `let` bindings when the data flows through transforms.
- **Immutability**: never mutate in-place. Use `atom` only for true runtime state (e.g. db connection). Prefer pure functions.
- **Error handling**: use `ex-info` with a data map. Catch at the boundary (handler layer), not deep inside service logic.

## Data Validation

- Use `clojure.spec.alpha` for data shapes at system boundaries (handler input, DB output, inter-service contracts).
- Define specs in a `model.clj` namespace alongside the data they describe.
- Use `s/keys :req-un` / `:opt-un` for maps with unqualified keys. Use namespaced keywords for internal domain specs.
- Prefer `s/valid?` + `s/explain-str` for user-facing errors; `s/assert` in dev for catching internal contract violations.

## HTTP — Pedestal Interceptors

- Never use Ring middleware chains or Compojure routing. Use **Pedestal** exclusively.
- Write interceptors as maps `{:name ::foo :enter (fn [ctx] ...) :leave (fn [ctx] ...)}`, wrapped with `(interceptor ...)`.
- Access request via `(:request ctx)`. Set response via `(assoc ctx :response {...})`.
- Use `cond->` when conditionally modifying `ctx` in `:enter`/`:leave`.
- Short-circuit by `assoc`-ing a `:response` in `:enter` (Pedestal will skip remaining interceptors).

## Stuart Sierra Component (JVM Services)

- All stateful resources (DB, HTTP server, external clients) must be a `defrecord` implementing `component/Lifecycle`.
- Implement both `(start [this] ...)` and `(stop [this] ...)`. `stop` must be idempotent (guard with `when`).
- Constructor function is `(defn new-foo [] {:foo (component/using (map->Foo {}) [:dep-a :dep-b])})`.
- System map built in `system.clj` via `(merge (component/system-map) (foo/new-foo) (bar/new-bar))`.
- Dependencies injected by key name into the record. Access via `(:dep-a this)` inside `start`.

## Database — next.jdbc

- Always acquire connections with `with-open`: `(with-open [c (jdbc/get-connection datasource)] ...)`.
- Use `rs/as-unqualified-lower-maps` as `:builder-fn` so result keys are plain keywords (`:id`, not `:table/id`).
- Use parameterized SQL vectors `["SELECT * FROM foo WHERE id = ?" id]` — never string interpolation.
- Cast JSONB columns explicitly: `?::jsonb`. Convert maps to JSON strings with `cheshire.core/generate-string` before inserting.
- UUID params: wrap with `(java.util.UUID/fromString id-str)` before passing to JDBC.

## Config — aero

- Config lives in `resources/config.edn`. Use `#profile {:dev {...} :prod {...}}` for env-specific values.
- Reference secrets with `#ref [:secrets :key]` after `#include "secrets.edn"`.
- Load config once at startup with `aero/read-config` and `{:profile (keyword release-flag)}`, through the project's config namespace if it has one.
- Access loaded config through the project's existing config accessor; don't re-read the file elsewhere.

## Handler Factory Pattern

- Handlers that need dependencies use the factory pattern: `(defn foo-handler [dep] (fn [request] ...))`.
- Stateless handlers (no deps) return the inner fn directly: `(defn bar-handler [] (fn [request] ...))`.
- Call factories when building the route table, passing components from the system map.

## ClojureScript / re-frame

- Namespace files: `db.cljs` (initial state + spec), `events.cljs`, `subscriptions.cljs`, `views.cljs`.
- Validate app-db with spec after every event in debug mode:
  ```cljs
  (def validate-spec
    (if goog.DEBUG
      (after (partial check-and-throw ::db/app-db))
      []))
  ```
- Use `reg-event-fx` when an event triggers effects (HTTP, routing). Use `reg-event-db` for pure state updates.
- JS interop: use `js/` prefix for globals, `clj->js` / `js->clj` at boundaries. Never write raw JS in Clojure files.

## shadow-cljs Targets

- Lambda / Node.js: `:target :node-library`, exports `handler`. Follow the output path in the existing `shadow-cljs.edn`.
- Web apps: `:target :browser`. Use the existing `:output-dir`, defaulting to `"public/js"`.

## Before Completing Any Task

1. Run `clj-kondo` on changed namespaces if available.
2. Check for reflection warnings (`(set! *warn-on-reflection* true)`) in JVM namespaces.
3. Verify spec validity at handler boundaries.
4. Ensure `stop` implementations are present and idempotent for any new Component.
