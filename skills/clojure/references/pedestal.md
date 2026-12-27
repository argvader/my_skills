# Pedestal

Pedestal only: no Ring middleware chains, no Compojure.

## Handlers are factories

Dependencies come in as arguments, never from a global.

```clojure
(ns myapp.handlers.order
  (:require [cheshire.core :as json]
            [myapp.order.service :as service]))

(defn- -json-response [status body]
  {:status  status
   :headers {"Content-Type" "application/json"}
   :body    (json/generate-string body)})

(defn list-handler [db]
  (fn [_request]
    (-json-response 200 (service/list-orders (:datasource db)))))

(defn get-handler [db]
  (fn [request]
    (let [id (parse-uuid (get-in request [:path-params :id]))]
      (if-let [order (some->> id (service/find-order (:datasource db)))]
        (-json-response 200 order)
        (-json-response 404 {:error "Order not found"})))))

(defn create-handler [db]
  (fn [request]
    (-json-response 201 (service/create-order! (:datasource db) (:json-params request)))))
```

`parse-uuid` returns nil for a malformed string, so a bad id is a 404, not a 500.

## Interceptors

```clojure
(ns myapp.interceptors
  (:require [cheshire.core :as json]
            [io.pedestal.interceptor :refer [interceptor]]))

(def require-auth
  (interceptor
   {:name  ::require-auth
    :enter (fn [ctx]
             (cond-> ctx
               (nil? (get-in ctx [:request :headers "authorization"]))
               (assoc :response {:status 401 :body "Unauthorized"})))}))

(def ^:private -status-by-type {:validation 400 :not-found 404 :conflict 409})

(defn- -root-cause [ex]
  ;; Pedestal wraps what a handler throws; the original is under :exception.
  (or (:exception (ex-data ex)) ex))

(def error-boundary
  (interceptor
   {:name  ::error-boundary
    :error (fn [ctx ex]
             (let [cause  (-root-cause ex)
                   status (get -status-by-type (:type (ex-data cause)) 500)]
               (when (= 500 status) (println "Unhandled error:" (str cause)))
               (assoc ctx :response
                      {:status  status
                       :headers {"Content-Type" "application/json"}
                       :body    (json/generate-string
                                 {:error (if (= 500 status) "Internal error" (ex-message cause))})})))}))
```

- Setting `:response` in `:enter` skips the remaining interceptors.
- Never send a 500's message to the client. Use the project's logger in place of `println`.
- `error-boundary` goes first in the vector, so it sees errors from everything after it.

## Routes

`:json-params` only exists when `body-params` is in the chain.

```clojure
(ns myapp.routes
  (:require [io.pedestal.http.body-params :refer [body-params]]
            [myapp.handlers.order :as order]
            [myapp.interceptors :as interceptors]))

(defn routes [db]
  (let [common [interceptors/error-boundary (body-params)]]
    #{["/orders"     :get  (conj common (order/list-handler db))   :route-name ::list-orders]
      ["/orders/:id" :get  (conj common (order/get-handler db))    :route-name ::get-order]
      ["/orders"     :post (conj common (order/create-handler db)) :route-name ::create-order]}))
```

Compose interceptors per route. Make one global only if every route truly needs it.
