# Testing ClojureScript

```bash
npx shadow-cljs compile test && node out/node-tests.js
node out/node-tests.js --test=myapp.slack-test          # one namespace
```

- Namespaces must end in `-test` to match `:ns-regexp`, and their directory must be on the
  classpath.
- Use `:autorun true` only with `watch`. In CI run `node` explicitly, so that a failure
  gives a non-zero exit code.
- Test pure functions. Call Lambda handlers with a synthetic event, not through `sls offline`.
- Code that needs a DOM goes in a separate `:browser-test` build.

**Async tests need `async`.** Without it the test returns before the assertion runs, and
passes without checking anything:

```clojure
(ns myapp.async-test
  (:require [cljs.test :refer [async deftest is]]))

(deftest resolves-with-doubled-value
  (async done
    (-> (js/Promise.resolve 21)
        (.then #(is (= 42 (* 2 %))))
        (.catch #(is false (str "rejected: " %)))
        (.finally done))))
```

`.catch` matters: without it a rejection surfaces as an unhandled error, not a failure.

## `.cljc` runs twice

Test shared namespaces under both the JVM runner and `:node-test`. Reader conditionals in
a test are fine; skipping a platform is not.

If the repo has `openspec/`, `:covers` claims work as described in the clojure skill's
`references/testing.md`. A `.cljc` test uses the same claim address on both platforms.

## Linting

clj-kondo handles `.cljs` and `.cljc`. It cannot see npm packages, so an unresolved
`["react" :as react]` is a shadow-cljs problem, not a lint one.
