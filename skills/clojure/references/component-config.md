# Component, REPL and config

## Components

Everything stateful (DB pool, HTTP server, external client, job runner) is a `defrecord`
implementing `component/Lifecycle`.

```clojure
(ns myapp.server
  (:require [com.stuartsierra.component :as component]
            [io.pedestal.http :as http]
            [myapp.routes :as routes]))

(defrecord Server [port db server]
  component/Lifecycle
  (start [this]
    (if server
      this
      (assoc this :server
             (-> {::http/routes (routes/routes db)
                  ::http/type   :jetty
                  ::http/port   port
                  ::http/join?  false}
                 http/create-server
                 http/start))))
  (stop [this]
    (when server (http/stop server))
    (assoc this :server nil)))

(defn new-server [{:keys [port]}]
  {:server (component/using (map->Server {:port port}) [:db])})
```

- Guard `start` and `stop` on the **field** (`server`), not the keyword: `(when :server ...)`
  is always true.
- End `stop` with `(assoc this :server nil)`, not `dissoc`, which turns the record into a map.
- `::http/join? false`, or `start` blocks the REPL.
- Constructors return `{:key component}` so the system is a merge:

```clojure
(ns myapp.system
  (:require [com.stuartsierra.component :as component]
            [myapp.db.store :as store]
            [myapp.server :as server]))

(defn new-system [config]
  (merge (component/system-map)
         (store/new-db (:db config))
         (server/new-server (:server config))))
```

Some projects instead pass bare components to `component/system-map`. Match what is there.

`-main` starts the system, then parks: `(component/start (system/new-system config)) @(promise)`.

## Reloaded REPL

`dev/user.clj`:

```clojure
(ns user
  (:require [clojure.tools.namespace.repl :as repl]
            [com.stuartsierra.component :as component]
            [myapp.config :as config]
            [myapp.system :as system]))

(defonce system nil)

(defn start []
  (alter-var-root #'system (fn [_] (component/start (system/new-system (config/read-env :dev))))))
(defn stop [] (alter-var-root #'system #(some-> % component/stop)))
(defn reset [] (stop) (repl/refresh :after 'user/start))
```

If `reset` leaves a port bound, something stateful is not a Component: look for a
`defonce` or top-level `atom`.

## aero

Single-app default, `resources/config.edn`:

```clojure
{:secrets #include "secrets.edn"
 :server  {:port #profile {:dev 8888 :prod 8080}}
 :db      #profile {:dev  {:dbtype "postgresql" :dbname "myapp" :host "localhost"}
                    :prod {:dbtype   "postgresql"
                           :dbname   "myapp"
                           :host     #ref [:secrets :db :host]
                           :user     #ref [:secrets :db :username]
                           :password #ref [:secrets :db :password]}}}
```

```clojure
(ns myapp.config
  (:require [aero.core :as aero]
            [clojure.java.io :as io]))

(defn read-env [release-flag]
  (aero/read-config (io/resource "config.edn") {:profile (keyword release-flag)}))
```

- `secrets.edn` is gitignored. Never commit a secret value.
- Read config once at startup and pass sections into constructors.
- Multi-module repos often use committed defaults instead, in `foundation/resources/env.edn`:
  `{PORT #or [#env PORT "8080"]}`, overridden by a gitignored `config.local.edn`.
- If config is cached behind a `delay` or `defonce`, edits need a restart, not just `reset`.
