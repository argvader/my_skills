# Slack Block Kit Reference

## Common Block Types

### Section with text
```clojure
{:type "section"
 :text {:type "mrkdwn" :text "*Bold* and _italic_ text"}}
```

### Section with fields (two-column)
```clojure
{:type "section"
 :fields [{:type "mrkdwn" :text "*Field 1*\nValue 1"}
           {:type "mrkdwn" :text "*Field 2*\nValue 2"}]}
```

### Divider
```clojure
{:type "divider"}
```

### Header
```clojure
{:type "header"
 :text {:type "plain_text" :text "My Header"}}
```

### Context (small text, metadata)
```clojure
{:type "context"
 :elements [{:type "mrkdwn" :text "Some metadata text"}]}
```

### Actions (buttons)
```clojure
{:type "actions"
 :elements [{:type "button"
              :text {:type "plain_text" :text "Click me"}
              :value "click_value"
              :action_id "button_click"}]}
```

## Full Response Shape

```clojure
;; Ephemeral (only visible to the user who ran /command)
{:response_type "ephemeral"
 :blocks [ ...blocks... ]}

;; Visible to whole channel
{:response_type "in_channel"
 :blocks [ ...blocks... ]}
```

For the 3-second limit and `response_url`, see `lambda-slack.md`.
