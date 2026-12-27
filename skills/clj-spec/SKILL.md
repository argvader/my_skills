---
name: clj-spec
description: Generate clojure.spec definitions for the data shapes in a Clojure or ClojureScript namespace. Use when adding specs, a model namespace, or validation at a boundary.
argument-hint: "[file path or namespace]"
---

# Generate specs

The target is the argument given with this skill.

1. **Read the target.** Given a namespace, find its file by the `ns` form. With no target,
   ask for one.
2. **Collect the shapes:** destructured `:keys`, map literals, response bodies, and maps
   passed to or returned from the db layer. Use migrations or SQL to settle types and
   nullability.
3. **Find the model namespace:** `model.clj` for the domain (for `handlers/order.clj`, look
   for `order/model.clj`), or `db.cljs` for re-frame app-db. Reuse specs already there.
4. **Write specs** in this shape:

```clojure
(ns myapp.order.model
  (:require [clojure.spec.alpha :as s]))

(s/def ::id uuid?)
(s/def ::amount (s/and number? pos?))
(s/def ::status #{"pending" "fulfilled" "cancelled"})
(s/def ::metadata (s/nilable map?))

;; Input and stored shapes differ: the database assigns id and status.
(s/def ::new-order (s/keys :req-un [::amount] :opt-un [::metadata]))
(s/def ::order (s/keys :req-un [::id ::amount ::status] :opt-un [::metadata]))
(s/def ::orders (s/coll-of ::order))
```

5. **Show the specs** and list every guess: string or keyword, nullable or required. Write
   them to the model file only if the user asked for the file to be changed or another skill
   is scaffolding it.

Pitfalls:

- `pos?` alone throws on a non-number. Use `(s/and number? pos?)`.
- `s/keys` checks a key's value even when the key is optional. Optional means it may be
  absent; use `s/nilable` if it may be nil.
- JSON and SQL give strings, not keywords. An enum spec must match the data at that boundary.
- `s/keys` does not reject unknown keys, so select the expected ones before writing input
  to a database.
- In `.cljs`, `clojure.spec.alpha` and `cljs.spec.alpha` both work; match the project.
