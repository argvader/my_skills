---
name: clojurescript
description: >-
  Conventions and patterns for ClojureScript: shadow-cljs builds, reagent and re-frame
  apps, cljs.test, AWS Lambda handlers with the Serverless Framework, Slack slash
  commands, and React Native. Use when writing, reviewing, testing, building or deploying
  .cljs code or editing shadow-cljs.edn, and for .cljc shared with the browser (together
  with the clojure skill).
---

# ClojureScript apps

**The existing project wins.** Read `shadow-cljs.edn`, `deps.edn`, `package.json` and one
neighbouring namespace first, and match them. The defaults here are for new code.

## Read the reference you need

| Task | Read |
|---|---|
| app-db, events, subscriptions, views, routing, styling | `references/re-frame.md` |
| cljs.test, async tests, `.cljc` on two platforms | `references/testing.md` |
| Lambda handlers, Serverless, Slack | `references/lambda-slack.md` |
| Block Kit JSON shapes | `references/slack-blocks.md` |

To generate specs, use `/clj-spec`.

This skill covers how to build it. To decide what a screen or flow should be, use the
`interface-design` skill first.

## Style

- Same naming and size rules as Clojure: kebab-case, `!` for side effects, under 20 lines.
- `js/` for globals. `clj->js` / `js->clj` only at boundaries. No raw JavaScript.
- Put logic in pure functions. Views and handlers stay thin.

## Builds

```clojure
;; shadow-cljs.edn
{:deps     {:aliases [:cljs-test]}
 :dev-http {3100 "resources/public"}
 :builds
 {:app    {:target     :browser
           :output-dir "resources/public/js"
           :asset-path "/js"
           :modules    {:main {:init-fn myapp.core/init}}}
  :lambda {:target    :node-library
           :output-to "serverless/handler.js"
           :exports   {:handler myapp.lambda/handler}}
  :test   {:target    :node-test
           :output-to "out/node-tests.js"
           :ns-regexp "-test$"}}}
```

Keep only the builds the app needs, and follow existing output paths. `:deps` names a
`deps.edn` alias; drop it if there is none.

```bash
npx shadow-cljs watch app        # hot reload
npx shadow-cljs release app      # minified build
npx shadow-cljs compile test && node out/node-tests.js
```

- The shadow-cljs versions in `deps.edn` and `package.json` must match.
- `react` and `react-dom` are npm dependencies that reagent does not install for you.
- Compose modules with `:local/root`, as on the JVM side.

## Other targets

- **React Native / Expo:** target `:react-native`.
- **Electric:** client and server compile from the same namespace.
- **ClojureDart** is not ClojureScript. It uses the `cljd` toolchain, not shadow-cljs.

## Before claiming done

```bash
npx shadow-cljs compile test && node out/node-tests.js
clj-kondo --lint src test
clojure -M:cljfmt check
```

If you changed a `.cljc` file, run the JVM suite too: passing on one platform is not green.
Report each command with its result, and say which were not run. "It compiles" is not a
test result.
