# UX plan template (fill in before any UI code)

Copy this into the task or PR description. Show it to the owner and get an OK before building.

## 1. Who opens this, and when
- Person: (example: a store owner on a paid plan, on desktop, checking yesterday's ads)
- What they did just before:
- What they will do just after:

## 2. Their questions, in the order they will ask them
1.
2.
3.

## 3. The finding that answers each question
One plain sentence each, with the rule behind it.

| Question | Finding shown (plain sentence) | Rule that produces it | Data source |
|---|---|---|---|
| Is my price higher than others? | "Yours is the second highest of 6 stores." | rank of our price among matched stores | price table |

A number with no finding next to it is not done.

## 4. Every element and what it does

| Element | Click | Hover | Keyboard | Empty / loading / error state |
|---|---|---|---|---|
| Store row | opens that store's ads | shows last-checked date | Enter opens | "No match found for this product" |
| Chart point | filters table to that day | tooltip with exact value | arrow keys move | hidden when fewer than 3 points |

If an element does nothing on click, say so on purpose. Users will click it.

## 5. Existing patterns this must match
Put screenshots of the nearest existing screens next to the plan. List the patterns to reuse:
- buttons (how many per row, which one is the main action)
- type sizes and classes
- how drill-downs open
- how methods are explained (tooltip, "how we measured" link)
- copy, share or export actions

## 6. ASCII mock

```
+--------------------------------------------------+
| Title that says what this shows                  |
| One-line finding                                 |
| [chart .................................]        |
| Store A   1,299   [Open ads]                     |
| Store B   1,450   [Open ads]                     |
+--------------------------------------------------+
```

## 7. What is out of scope
-
