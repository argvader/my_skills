---
description: Flatten nested if/else (value V3)
astCondition:
  - "if ($A) { $$$PRE if ($B) { $$$X } else { $$$Y } $$$POST }"
  - "if ($A) { $$$T } else { $$$PRE if ($B) { $$$X } $$$POST }"
  - "if $A { $$$PRE if $B { $$$X } else { $$$Y } $$$POST }"
  - "if $A { $$$T } else { $$$PRE if $B { $$$X } $$$POST }"
  - "if ($A) { $$$PRE; if ($B) { $$$X; } else { $$$Y; } $$$POST; }"
  - "if ($A) { $$$T; } else { $$$PRE; if ($B) { $$$X; } $$$POST; }"
  - "if ($A) { if ($B) { $$$X; } else { $$$Y; } }"
  - "if ($A) { $$$T; } else { if ($B) { $$$X; } }"
  - "if $A:\n    $$$PRE\n    if $B:\n        $$$X\n    else:\n        $$$Y"
  - "if $A:\n    if $B:\n        $$$X\n    else:\n        $$$Y"
scope: "tool:edit, tool:write"
interruptMode: never
---
This code nests an if/else inside another branch (V3). Nesting is easy to write but costs simplicity later.

Flatten it: return early, combine the conditions, use a lookup or pattern match, or extract a well-named function. If nesting really is the simplest form here, keep it and say why.
