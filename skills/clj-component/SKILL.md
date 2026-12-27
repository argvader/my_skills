---
name: clj-component
description: Add a Stuart Sierra Component to a Clojure service and wire it into the system map. Use when adding anything stateful, such as a database pool, HTTP client, cache, queue consumer or job runner.
argument-hint: "[component name] [what it manages] [app path]"
---

# Add a component

Use any arguments given with this skill.

1. **Find the service** by searching for `system.clj`. Ask only for what the arguments and
   the project leave unclear: the name, what it manages, or which of several services.
2. **Read** `system.clj` and one existing component. Match its constructor shape, logging
   and how config reaches it.
3. **Create** `<source-root>/<app>/<component_name>.clj`:

```clojure
(ns myapp.mailer
  (:require [com.stuartsierra.component :as component]))

(defn- -connect [config] {:connected-to (:host config)}) ; TODO: real client
(defn- -disconnect [_client] nil)                         ; TODO: real teardown

(defrecord Mailer [config client]
  component/Lifecycle
  (start [this]
    (if client
      this
      (assoc this :client (-connect config))))
  (stop [this]
    (when client (-disconnect client))
    (assoc this :client nil)))

(defn new-mailer [config]
  {:mailer (map->Mailer {:config config})})
```

   With dependencies, add a record field for each and wrap the record:
   `(component/using (map->Mailer {:config config}) [:db])`.

4. **Wire it** into `system.clj`: add the require and merge `(mailer/new-mailer (:mailer config))`.
5. **Add config** keys to the project's config file. Reference secrets; never write a
   secret value into a committed file.
6. **Verify:** `start` twice opens one resource, `stop` twice does not throw, and every key
   in `component/using` exists in the system map. Run this at a REPL or in a test where
   possible, and lint with clj-kondo if available.

Rules: guard on the field (`client`), not the keyword (`:client`), which is always truthy.
Use `(assoc this :client nil)`, not `dissoc`. No global atoms.
