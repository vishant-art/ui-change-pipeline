#!/bin/sh
# Git pre-commit hook: block commits that touch UI files until the design gate passes.
# Install:  cp pre-commit-design-gate.sh .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
#
# Config (env vars or edit the defaults below):
#   DESIGN_GATE_CMD       command that exits 0 when the gate passes.
#                         Default: "node tests/design-gate.mjs"
#   DESIGN_GATE_PATTERN   extended regex for UI file paths.
#                         Default: '\.(css|scss|html|jsx|tsx|vue|svelte)$'
# Skip once (and say so in the commit message):  SKIP_DESIGN_GATE=1 git commit ...
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
  sed -n '2,11p' "$0"; exit 0
fi
[ "$SKIP_DESIGN_GATE" = "1" ] && { echo "design gate SKIPPED by SKIP_DESIGN_GATE=1"; exit 0; }
pattern=${DESIGN_GATE_PATTERN:-'\.(css|scss|html|jsx|tsx|vue|svelte)$'}
cmd=${DESIGN_GATE_CMD:-"node tests/design-gate.mjs"}
ui=$(git diff --cached --name-only --diff-filter=ACMR | grep -E "$pattern")
[ -z "$ui" ] && exit 0
echo "UI files staged:"; echo "$ui" | sed 's/^/  /'
echo "Running design gate: $cmd"
if sh -c "$cmd"; then
  echo "design gate PASSED"; exit 0
else
  echo "design gate FAILED: commit blocked. Fix the findings, or SKIP_DESIGN_GATE=1 with a reason."; exit 1
fi
