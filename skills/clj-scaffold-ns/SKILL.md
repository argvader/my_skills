---
name: clj-scaffold-ns
description: Scaffold a Clojure namespace in the handler, service, db or model layer, matching the project's layout. Use when adding a new domain, endpoint or database namespace. For stateful components use clj-component.
argument-hint: "[domain] [handler|service|db|model|all] [app path]"
---

# Scaffold a namespace

Use any arguments given with this skill.

1. **Find the app.** Search for `deps.edn` from the working directory. Take the source root
   from `:paths` and the root namespace from existing files. Ask only for what the arguments
   and the project leave unclear: the domain, the layer, or which of several apps.
2. **Match the project.** Read a neighbouring namespace of the same layer. If it differs
   from the defaults below, follow the project.
3. **Load the patterns** from the `clojure` skill and adapt its `order` example:

| Layer | Default namespace | Pattern |
|---|---|---|
| handler | `<app>.handlers.<domain>` | `references/pedestal.md` |
| service | `<app>.<domain>.service` | below |
| db | `<app>.db.<domain>` | `references/database.md` |
| model | `<app>.<domain>.model` | the `clj-spec` skill |

```clojure
(ns myapp.order.service
  (:require [clojure.spec.alpha :as s]
            [myapp.db.order :as db]
            [myapp.order.model :as model]))

(defn- -validate! [spec data]
  (when-not (s/valid? spec data)
    (throw (ex-info (s/explain-str spec data) {:type :validation})))
  data)

(defn list-orders [ds] (db/find-all ds))

(defn find-order [ds id] (db/find-by-id ds id))

(defn create-order! [ds data]
  (->> data (-validate! ::model/new-order) (db/create! ds)))
```

4. **Check the calls line up.** Every function a layer calls must exist in the next one. If
   it does not, scaffold that too or say what is missing.
5. **Never overwrite an existing file.** Add to it, or ask.
6. **Write the files**, using real table and column names from migrations or existing SQL.
   Mark anything you had to guess with a `TODO`.
7. **Wire it up:** add routes for a handler. Lint the changed files with clj-kondo if
   available, and report what was created, wired and left as a `TODO`.

File names use underscores: `order-item` goes in `order_item.clj`.
