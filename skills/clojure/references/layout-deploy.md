# Layout, modules and deploy

## Single app

```
deps.edn  tests.edn  .clj-kondo/config.edn
dev/user.clj
resources/config.edn
src/<app>/{core,system,server,routes,config}.clj
src/<app>/{handlers,db}/<domain>.clj
src/<app>/<domain>/{model,service}.clj
test/<app>/...
```

## Multi-module repo

```
deps.edn              # every module on one classpath; holds :test
tests.edn  test/      # the only test directory
ontology/             # .cljc contracts shared by JVM and browser
foundation/           # config and shared infrastructure
analytics/            # pure module: depends on ontology only
platform/api/         # an app: core, system, server
```

- Each module has its own `deps.edn` with `:paths ["src"]` and only the deps it needs.
- Compose with `:local/root`, never a shared source path such as `"../../../libs"`. Where
  that older layout exists, work with it, but do not add it to a new module.
- Dependencies point one way: `ontology <- foundation <- modules <- platform/*`. Nothing
  depends on `platform`.
- Keep pure modules pure. If one seems to need config or HTTP, the code belongs in the app.

Run app aliases from the app directory; run tests and lint from the root.

## Build and deploy

Alias names vary, so check `deps.edn` first. A common set, in order:

```bash
clojure -M:uberdeps      # build the uberjar
clojure -M:push-image    # build the image and push it to ECR
clojure -M:release       # deploy that image to ECS
```

`push-image` must finish before `release`. Both change shared systems: run them only when
the user has asked for a deploy.

## Troubleshooting

- **No tests found:** `tests.edn` is in the wrong directory, or `:test-paths` does not match.
- **Config not found:** `resources` is missing from `:paths`, or the profile is misspelled.
- **Docker build fails:** check that the uberjar was built first.
- **nREPL will not connect:** use the port the `:nrepl` alias printed.
