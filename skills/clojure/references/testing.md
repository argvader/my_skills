# Testing with kaocha

`tests.edn` beside the `deps.edn` that has the `:test` alias:

```clojure
#kaocha/v1 {:tests [{:id :unit :test-paths ["test"]}]}
```

```clojure
:test {:extra-paths ["test"]
       :extra-deps  {lambdaisland/kaocha {:mvn/version "1.91.1392"}}
       :main-opts   ["-m" "kaocha.runner"]}
```

```bash
clojure -M:test                                    # everything
clojure -M:test --focus myapp.order.service-test   # one namespace
clojure -M:test --watch                            # red-green loop
```

- Mirror the source tree: `myapp.order.service` is tested by `myapp.order.service-test`.
- One behaviour per `deftest`, named for the behaviour: `rejects-negative-amounts`, not
  `test-create`. Use `are` for a table of inputs.
- Say in a comment or `testing` string what pins a non-obvious expected value.
- Test services and pure functions directly; keep handler tests few.
- Anything needing a live external service gets a stub component or its own suite id.
- If code looks untestable, say so. Do not weaken the assertion.

Start systems in a fixture, never at the top level:

```clojure
(def ^:dynamic *system* nil)

(defn with-system [f]
  (let [s (component/start (system/new-system (config/read-env :test)))]
    (try (binding [*system* s] (f))
         (finally (component/stop s)))))

(use-fixtures :once with-system)
```

## Linting

After adding or bumping a dependency, import its hook configs to avoid false positives on
macros, then commit `.clj-kondo/imports/`:

```bash
clj-kondo --lint "$(clojure -Spath)" --copy-configs --skip-lint
clj-kondo --lint "$(clojure -Spath)" --dependencies --parallel
```

Narrow a rule in `.clj-kondo/config.edn`, with a reason, rather than scattering ignores.

## Scenario coverage: only if the repo has `openspec/`

A test that satisfies an OpenSpec scenario says which one:

```clojure
(deftest ^{:covers ["spec-catalog/Capability Discovery/Nested path is preserved"]}
  nested-path-is-preserved
  ...)
```

- The address is `<capability-path>/<requirement header>/<scenario name>`, verbatim and
  case-sensitive. Only the capability part may contain a slash.
- One scenario per `deftest` normally. Do not pad the vector.
- No scenario, no `:covers`.
- Write the failing test first. It must fail on the assertion, not on an import or config error.
- Renaming a requirement means updating every claim under it in the same change.
