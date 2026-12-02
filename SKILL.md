---
name: ui-change-pipeline
description: The ordered routine for every UI change, enforced by hooks so it is not skipped. Plan the user's questions and every click first, then apply chart, product-shot and motion rules, de-slop, run a guideline review and an independent critique, score before and after, and get the owner's OK. Includes a Claude Code PreToolUse hook and a git pre-commit gate. Use for "change this screen", "redesign this page", "add a chart to the report", "UI review before commit".
---

# UI change pipeline

Most bad UI that agents ship is not caused by missing skills. The skills were installed, and the agent skipped them. This pipeline fixes the order of steps and makes two of them automatic: a hook that prints the checklist the moment a UI file is edited, and a commit gate that blocks UI commits until the checks pass.

## When to use

- Any change to a screen, page, panel, report section, email template or component that a user sees.
- Adding a chart, table or number to an existing screen.
- Before committing UI files.

Not for back-end work, copy-only edits (use the [`plain-english-copy-gate`](https://github.com/vishant-art/plain-english-copy-gate) skill), or throwaway prototypes nobody else will see.

## Inputs you need

- The screen or feature to change, and screenshots of the screens next to it.
- Which design skills you have installed. This pipeline names common public ones: `dataviz`, `stageshow`, `ux-motion`, `emil-design-eng`, `impeccable`, `web-design-guidelines`, `design-review`. Use your own equivalents if you have different ones.
- A design gate command for your repo: a script that exits 0 when the checks pass (unit tests, lint of changed lines, a slop score against a saved baseline). The [`ai-design-tells-gate`](https://github.com/vishant-art/ai-design-tells-gate) skill has a scoring method you can build it from.
- A real browser that can take screenshots at desktop and phone widths (Playwright, Puppeteer or the gstack browse tool).

## The order

### 0. Plan from the user, before any code

Fill in `references/ux-plan-template.md`:
1. Who opens this screen, and when.
2. Their questions, in the order they will ask them.
3. The plain-sentence finding that answers each question, and the rule behind it.
4. What every element does on click, hover and keyboard, plus empty, loading and error states.
5. Screenshots of the nearest existing screens, and the patterns this must reuse.
6. An ASCII mock.

Show the plan to the owner and get an OK before writing UI code.

Why: an agent asked for "a price comparison section" built a sentence list, then a table, then a sparkline, each on request, none of which said what the numbers meant or did anything on click. The owner's verdict: built for the sake of building. Numbers alone are not done. Each part needs a finding line and a defined interaction.

If the owner says "you decide": still write the plan, then build the final version in one pass. Put the new part next to screenshots of the existing screens and match their patterns before the first mock. Do not show a half-matching mock and then list its gaps. Each extra round costs the owner's time and your tokens.

### 1. Charts and numbers

Load the `dataviz` skill (or your chart rules). Pick the chart form from the question first, colour last. Validate the palette in light and dark mode. Every chart gets a one-line finding above it in plain words.

### 2. Product shots and illustrations

If the screen shows the product inside the product (a hero, an onboarding card, a "what you will see" picture), use `stageshow` rules: one focal object, real words only where they tell the story, crop off an edge, no boxed fake windows floating in space.

### 3. Motion

Load `ux-motion` and the `emil-*` skills if you have them. Defaults that hold up:
- UI motion under 300 ms.
- Close faster than open.
- Less motion on things used many times a day.
- Always respect reduced-motion settings.

### 4. De-slop

Check the screen against an AI-design-tells list (see the [`ai-design-tells-gate`](https://github.com/vishant-art/ai-design-tells-gate) skill): tiny all-caps eyebrows, an arrow on every button, one italic word in the headline, everything in a card, pulsing dots, gradient text. Run `impeccable` if installed (read its craft rules before the edit, run its detector after). Then run your design gate command and note the score.

### 5. Guideline review

Run `web-design-guidelines` (or a similar review) on the changed files: buttons that are not buttons, missing focus states, forms without labels, phone layouts that scroll sideways, contrast.

### 6. Independent critique

Start a separate agent with no knowledge of your intent. Give it the screenshots at full size (desktop 1440 and 1280, phone 390) and the plan from step 0. Ask: what is unclear, what is broken, what looks generated. Do not give it your opinion of the design first. It will agree with you.

Look at the screenshots yourself as well, at full size, not as thumbnails. An agent's "checked in screenshots" is not your check: a broken chart and a misaligned signup button both went out that way.

### 7. Score and sign-off

Report the gate score before and after. Show the owner a before and after pair at full size. Then commit.

## Enforce it with hooks

Rules that live only in a notes file get skipped. Two scripts make the order hard to miss.

### The checklist hook (Claude Code)

`scripts/ui-checklist-hook.sh` is a PreToolUse hook. When the agent edits a file matching your UI patterns, it injects the checklist into the agent's context at that moment. For other files it prints nothing.

Add to `.claude/settings.json` (project) or `~/.claude/settings.json` (user):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [
          { "type": "command",
            "command": "UI_HOOK_PATTERNS='*/src/ui/* *.css *.tsx' sh /path/to/ui-checklist-hook.sh" }
        ]
      }
    ]
  }
}
```

Set `UI_HOOK_CHECKLIST=/path/to/checklist.txt` to print your own list instead of the built-in one. Test it:

```bash
echo '{"tool_input":{"file_path":"src/app.css"}}' | sh scripts/ui-checklist-hook.sh
```

Needs `jq`. Use the `update-config` skill if you want help editing settings.

### The commit gate (git)

`scripts/pre-commit-design-gate.sh` blocks a commit when staged files match the UI pattern and the gate command fails.

```bash
ls .git/hooks/pre-commit 2>/dev/null && echo "you already have a pre-commit hook: merge by hand"
cp scripts/pre-commit-design-gate.sh .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
export DESIGN_GATE_CMD="node tests/design-gate.mjs"      # your gate
export DESIGN_GATE_PATTERN='^src/(ui|pages)/.*\.(css|tsx)$'
```

The `export` lines last only for that terminal. To make them stick, edit the two defaults near the top of the copied hook instead.

`SKIP_DESIGN_GATE=1 git commit ...` skips it once. Say why in the commit message.

What the hooks cannot do: they cannot run the judgement steps (plan, critique, owner sign-off). Those stay manual, which is why the report must say which steps ran.

## Rules and why

- **Plan before code.** A screen without findings and click behaviour gets rebuilt three times.
- **Load the skill, then build.** Hand-rolled UI drifts back to the default generated look within one screen.
- **Hooks over memory.** An agent will read a rule, agree with it, and skip it two sessions later. A hook fires every time.
- **Critique from a fresh agent.** The agent that built it is the worst judge of it.
- **Full-size screenshots.** Thumbnails hide misaligned text, clipped labels and broken charts.
- **Report what ran.** "Steps 0-5 and 7 ran; step 6 (independent critique) did not, no time" is honest and lets the owner decide.

## Common traps

- Treating the gate score as the review. A good score with a confusing screen is still a confusing screen.
- Building a new pattern (a new button style, a new drill-down) when the product already has one.
- Showing the owner a mock "to get feedback" when they asked you to decide.
- A hook pattern that is too wide (every `.js` file), so the checklist fires on back-end edits and the agent learns to ignore it.
- Skipping the phone width because the product is "desktop first". Check it anyway; someone will open it on a phone.

## Worked example

Example task: add a "how your price compares" section to a report.

0. Plan: the user is a store owner. Questions: is my price high, who is cheaper, by how much, since when. Findings: "Yours is the second highest of 6 stores", "3 stores are cheaper by 8-15%". Clicks: each store row opens that store's ads; a chart point filters the table to that day. Empty state: "No matching product found in other stores." Owner said OK.
1. Chart: a dot plot of prices, ours highlighted, palette validated.
3. Motion: rows fade in at 150 ms, reduced motion turns it off.
4. De-slop: removed an all-caps eyebrow and an arrow on the button. Gate score before 71, after 84 (example numbers).
5. Guideline review: the store rows were divs with click handlers; changed to buttons with focus rings.
6. Fresh agent on 1440, 1280 and 390 px screenshots: flagged the price column wrapping at 390. Fixed.
7. Showed before and after. Committed after the gate passed.

Report line: "Steps 0-7 ran. Gate 71 to 84."

## What good output looks like

- The UX plan, agreed before code.
- Before and after screenshots at desktop and phone widths, at full size.
- Gate score before and after.
- A list of the steps that ran and the steps that did not, with the reason.
- Findings from the independent critique and what was fixed.
