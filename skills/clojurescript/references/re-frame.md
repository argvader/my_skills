# re-frame and reagent

Data flows one way: event → app-db → subscription → view.

| File | Holds |
|---|---|
| `db.cljs` | initial state and the `::app-db` spec |
| `events.cljs` | event handlers and effects |
| `subscriptions.cljs` | `reg-sub` |
| `views.cljs` | reagent components |
| `core.cljs` | `init` and mounting |

A small app may keep db, events and subs in one `state.cljs`. Leave it that way unless asked.

## app-db

```clojure
(ns myapp.db
  (:require [cljs.spec.alpha :as s]))

(s/def ::loading? boolean?)
(s/def ::error (s/nilable string?))
(s/def ::items (s/coll-of map?))
(s/def ::app-db (s/keys :req-un [::loading? ::error ::items]))

(def default-db {:loading? false :error nil :items []})
```

## Events and effects

`reg-event-db` for pure state changes, `reg-event-fx` when there are effects. Attach
`validate-spec` to **every** event that changes app-db, including `reg-event-fx`.

```clojure
(ns myapp.events
  (:require [cljs.spec.alpha :as s]
            [myapp.db :as db]
            [re-frame.core :as rf]))

(defn check-and-throw [spec db]
  (when-not (s/valid? spec db)
    (throw (ex-info (str "app-db spec failed: " (s/explain-str spec db))
                    (s/explain-data spec db)))))

(def validate-spec
  (if goog.DEBUG
    (rf/after (partial check-and-throw ::db/app-db))
    []))

(rf/reg-event-db :initialize-db validate-spec (fn [_ _] db/default-db))

(rf/reg-event-fx
 :fetch-items
 validate-spec
 (fn [{:keys [db]} _]
   {:db         (assoc db :loading? true :error nil)
    :fetch-json {:url        "/api/items"
                 :on-success [:fetch-items-success]
                 :on-failure [:fetch-items-failure]}}))

(rf/reg-event-db
 :fetch-items-success
 validate-spec
 (fn [db [_ items]] (assoc db :items items :loading? false)))

(rf/reg-event-db
 :fetch-items-failure
 validate-spec
 (fn [db [_ message]] (assoc db :error message :loading? false)))

(defn- -read-json [^js response]
  (if (.-ok response)
    (.json response)
    (throw (js/Error. (str "HTTP " (.-status response))))))

(rf/reg-fx
 :fetch-json
 (fn [{:keys [url on-success on-failure]}]
   (-> (js/fetch url)
       (.then -read-json)
       (.then #(rf/dispatch (conj on-success (js->clj % :keywordize-keys true))))
       (.catch #(rf/dispatch (conj on-failure (.-message ^js %)))))))
```

If the project already uses `:http-xhrio` or another HTTP effect, use that. `fetch` does
not reject on a 4xx or 5xx, hence the `.-ok` check.

## Subscriptions

Extract first, then derive:

```clojure
(ns myapp.subscriptions
  (:require [re-frame.core :as rf]))

(rf/reg-sub :items (fn [db _] (:items db)))
(rf/reg-sub :loading? (fn [db _] (:loading? db)))
(rf/reg-sub :active-items :<- [:items] (fn [items _] (filter :active items)))
```

## Views and mounting

```clojure
(ns myapp.views
  (:require [re-frame.core :as rf]))

(defn item-list []
  (if @(rf/subscribe [:loading?])
    [:div "Loading..."]
    [:ul
     (for [{:keys [id name]} @(rf/subscribe [:active-items])]
       ^{:key id} [:li name])]))
```

```clojure
(ns myapp.core
  (:require [myapp.events]
            [myapp.subscriptions]
            [myapp.views :as views]
            [re-frame.core :as rf]
            [reagent.dom.client :as rdc]))

(defonce ^:private root (delay (rdc/create-root (js/document.getElementById "app"))))

(defn ^:dev/after-load mount! []
  (rf/clear-subscription-cache!)
  (rdc/render @root [views/item-list]))

(defn init []
  (rf/dispatch-sync [:initialize-db])
  (mount!))
```

- `core` must require events and subscriptions even though it does not call them, or they
  are never registered.
- Key every list item. No HTTP, `js/` state or app-db access in views.

## Routing, config and styling

- Use the project's router through a `:navigate` event; do not call `history.pushState`
  from views. With no router, keep the current page in one app-db key and add a library
  only when shareable deep links are needed.
- To set the API origin at deploy time, read a global from `index.html`:
  `(or (some-> js/window .-MYAPP_API) "http://localhost:8080")`.
- Design tokens shared by JVM and browser go in a `.cljc` namespace. Follow whatever
  styling system the project already uses.
