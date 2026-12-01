#!/bin/sh
# Claude Code PreToolUse hook (matcher: Edit|Write|MultiEdit).
# When the agent edits a UI file, put the UI change checklist in front of it at that moment,
# so the order of steps does not depend on the agent remembering a rule.
#
# Config (env vars, set in the hook command or your shell):
#   UI_HOOK_PATTERNS   space-separated shell globs for UI files.
#                      Default: "*.css *.scss *.html *.jsx *.tsx *.vue *.svelte"
#   UI_HOOK_CHECKLIST  path to a text file with your checklist. Default: built-in list below.
#
# Test:  echo '{"tool_input":{"file_path":"src/app.css"}}' | sh ui-checklist-hook.sh
# Needs: jq
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  sed -n '2,13p' "$0"; exit 0
fi
command -v jq >/dev/null 2>&1 || exit 0
f=$(jq -r '.tool_input.file_path // empty')
[ -z "$f" ] && exit 0
patterns=${UI_HOOK_PATTERNS:-"*.css *.scss *.html *.jsx *.tsx *.vue *.svelte"}
hit=""
set -f  # stop the globs expanding against files in the current directory
for p in $patterns; do
  # shellcheck disable=SC2254
  case "$f" in $p) hit=1; break ;; esac
done
set +f
[ -z "$hit" ] && exit 0

if [ -n "$UI_HOOK_CHECKLIST" ] && [ -f "$UI_HOOK_CHECKLIST" ]; then
  msg=$(cat "$UI_HOOK_CHECKLIST")
else
  msg='UI EDIT. Follow the UI change pipeline, in order:
0) Plan first: who opens this, their questions in order, the finding that answers each, what every click/hover/key does. Shown and agreed before code.
1) Charts and numbers: dataviz rules (form first, colour last, validate the palette).
2) Product shots: one focal object, real words, cropped off an edge.
3) Motion: under 300 ms, close faster than open, less motion for things used often, reduced-motion respected.
4) De-slop: check against the AI design tells list; run the design gate script.
5) Guideline review: buttons, forms, focus, phone layout.
6) Independent critique agent on screenshots at full size.
7) Score before and after. Show the owner before/after.
Report which steps ran and which did not.'
fi
jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$m}}'
