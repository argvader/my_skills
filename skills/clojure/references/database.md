# next.jdbc

```clojure
(ns myapp.db.order
  (:require [cheshire.core :as json]
            [next.jdbc :as jdbc]
            [next.jdbc.result-set :as rs]))

(def ^:private -opts {:builder-fn rs/as-unqualified-lower-maps})

(defn find-all [ds]
  (with-open [c (jdbc/get-connection ds)]
    (jdbc/execute! c ["SELECT * FROM orders ORDER BY created_at"] -opts)))

(defn find-by-id [ds id]
  (with-open [c (jdbc/get-connection ds)]
    (jdbc/execute-one! c ["SELECT * FROM orders WHERE id = ?" id] -opts)))

(defn create! [ds {:keys [amount metadata]}]
  (with-open [c (jdbc/get-connection ds)]
    (jdbc/execute-one! c
                       ["INSERT INTO orders (amount, metadata) VALUES (?, ?::jsonb) RETURNING *"
                        amount (json/generate-string metadata)]
                       -opts)))
```

- Functions take the datasource as an argument. No global `@db`.
- `with-open` around every connection. Results must be realised inside it; `execute!` does
  that, `plan` does not.
- Parameterised SQL only, never string interpolation. Table or column names that vary come
  from a fixed allowlist.
- UUID columns need a `java.util.UUID`, not a string. Convert at the boundary with
  `parse-uuid`, or `java.util.UUID/fromString` when the string is already trusted.
- JSONB: write with `?::jsonb` and `json/generate-string`. Reads return a `PGobject`, which
  cheshire cannot encode. Convert it with `(json/parse-string (.getValue ^PGobject v) true)`,
  or extend `rs/ReadableColumn` once in the db component's namespace:

```clojure
(extend-protocol rs/ReadableColumn
  org.postgresql.util.PGobject
  (read-column-by-label [v _] (-read-pg v))
  (read-column-by-index [v _ _] (-read-pg v)))
```

  where `-read-pg` parses `json`/`jsonb` types and returns the string value for others.
- Several writes that must succeed together: `(jdbc/with-transaction [tx ds] ...)`, passing
  `tx` on. Functions called with `tx` must not wrap it in `with-open`, which would close it.
