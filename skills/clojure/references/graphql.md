# GraphQL with lacinia

Needs `com.walmartlabs/lacinia-pedestal`, which brings in lacinia.

Version 1.3.1 depends on `com.rpl/rama-shaded-asm`, which is not on Maven Central or
Clojars. If the classpath fails to build over it, add this to `deps.edn`:

```clojure
:mvn/repos {"redplanet" {:url "https://nexus.redplanetlabs.com/repository/maven-public-releases"}}
```

An EDN file cannot hold functions, so `resources/schema.edn` names each resolver with a
keyword and code swaps in the function:

```clojure
{:objects
 {:Commit {:fields {:sha    {:type String}
                    :author {:type String}}}}
 :queries
 {:commits {:type    (list :Commit)
            :args    {:repo {:type (non-null String)}}
            :resolve :query/commits}}}
```

```clojure
(ns myapp.schema
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [com.walmartlabs.lacinia.schema :as schema]
            [com.walmartlabs.lacinia.util :as util]))

(defn resolve-commits [find-commits]
  (fn [_context {:keys [repo]} _parent]
    (find-commits repo)))

(defn load-schema [{:keys [find-commits]}]
  (-> (io/resource "schema.edn")
      slurp
      edn/read-string
      (util/attach-resolvers {:query/commits (resolve-commits find-commits)})
      schema/compile))
```

- A resolver returns the value itself, not `{:data ...}`; lacinia builds that envelope.
- Report an error with `(com.walmartlabs.lacinia.resolve/resolve-as nil {:message "..."})`.
- If the schema is a Clojure map in code instead of EDN, put functions directly on
  `:resolve` and skip `attach-resolvers`.
- `util/inject-resolvers` is the alternative with no placeholders. Its keys name the
  location: `{:queries/commits f}`.
- Prefer `String` with a `:description` listing allowed values over an enum when the
  vocabulary already lives in Clojure, to avoid a third mapping.

Serving it, inside the server component's `start`:

```clojure
(ns myapp.graphql-server
  (:require [com.walmartlabs.lacinia.pedestal2 :as lp]
            [io.pedestal.http :as http]))

(defn create [compiled-schema port app-context]
  (-> (lp/default-service compiled-schema {:port port :app-context app-context})
      http/create-server))
```

`default-service` serves POST `/api` and GraphiQL at `/ide`. It is meant for getting
started: for production, build the service map from `lp/default-interceptors` and leave
GraphiQL out. `app-context` is the first argument each resolver receives.
