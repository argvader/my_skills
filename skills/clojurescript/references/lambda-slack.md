# Lambda and Slack

Target `:node-library`; see the build config in `SKILL.md`. `serverless.yml` points at the
exported `handler`.

## Handler

Return a promise. AWS removed callback-style handlers from the Node.js 24 runtime, and a
promise works on older ones too. Keep the handler a thin adapter over a pure function.

`event.body` is a **string**, so `js->clj` alone does not parse it. Slack sends slash
commands URL-encoded; most other clients send JSON.

```clojure
(ns myapp.lambda
  (:require [myapp.slack :as slack]))

(defn raw-body [^js event]
  (let [body (or (.-body event) "")]
    (if (.-isBase64Encoded event)
      (.toString (js/Buffer.from body "base64") "utf8")
      body)))

(defn parse-form [s]
  (-> (js/URLSearchParams. s)
      js/Object.fromEntries
      (js->clj :keywordize-keys true)))

(defn json-response [status body]
  #js {:statusCode status
       :headers    #js {"Content-Type" "application/json"}
       :body       (js/JSON.stringify (clj->js body))})

(defn handler [event _context]
  (-> (js/Promise.resolve (raw-body event))
      (.then parse-form)
      (.then slack/handle)
      (.then #(json-response 200 %))
      (.catch (fn [error]
                (js/console.error error)
                (json-response 500 {:error "Internal error"})))))
```

```clojure
(ns myapp.slack)

(defn handle [{:keys [text]}]
  {:response_type "in_channel"
   :blocks [{:type "section"
             :text {:type "mrkdwn" :text (str "*Result:* " text)}}]})
```

For JSON input, replace `parse-form` with
`#(js->clj (js/JSON.parse %) :keywordize-keys true)`.

## Slack rules

- **Verify the signature** before trusting a request: HMAC-SHA256 of `v0:<timestamp>:<raw body>`
  with the signing secret, compared to `x-slack-signature` using `crypto.timingSafeEqual`.
  Reject timestamps older than five minutes. Use the raw body, not the parsed one.
- **Answer within 3 seconds.** For slower work, acknowledge first and post the result to
  `response_url` later.
- **Do not do the slow work after returning.** Lambda may freeze the process once the
  handler resolves. Hand the work to a second function (asynchronous invoke or SQS), await
  that hand-off, then acknowledge.

## Running and deploying

```bash
npx shadow-cljs watch lambda     # terminal 1
sls offline                      # terminal 2
npx shadow-cljs release lambda   # production build, before deploying
sls deploy
```

- Restart `sls offline` to pick up newly compiled output.
- Projects may wrap these as `clojure -M:watch`, `:build` and `:deploy`; prefer the aliases.
- `sls deploy` changes live infrastructure: run it only when the user asks for a deploy.
- **Handler not found:** `:exports` in `shadow-cljs.edn` does not match the var, or
  `serverless.yml` points at a different file.
